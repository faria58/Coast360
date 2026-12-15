import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/outbox_edit.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/money_text.dart';
import '../../../../core/widgets/searchable_picker.dart';
import '../cubit/loan_proposal_cubit.dart';

/// Loan proposal.
///
/// Field layout follows the vendor's existing web screen (`COAST Foundation.pdf`
/// in docs). Everything it needs — groups, members, 22 components with their
/// amount bands, 131 purposes, and the member's savings and existing loans —
/// comes from the local database, so an officer can raise a proposal in a
/// village with no signal.
///
/// There is no submission endpoint, so a completed proposal is queued locally.
///
/// With [outboxId] it edits a proposal still waiting in that queue (opened
/// from the Sync screen): the form is filled from it, and saving replaces it.
class LoanProposalScreen extends StatelessWidget {
  const LoanProposalScreen({super.key, this.outboxId});

  final int? outboxId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = getIt<LoanProposalCubit>();
        // The queued choices are matched against the loaded lists, so the
        // queue is read only once those are in.
        cubit.load().then((_) {
          final id = outboxId;
          if (id != null && !cubit.isClosed) cubit.loadQueued(id);
        });
        return cubit;
      },
      child: const _ProposalView(),
    );
  }
}

class _ProposalView extends StatefulWidget {
  const _ProposalView();

  @override
  State<_ProposalView> createState() => _ProposalViewState();
}

class _ProposalViewState extends State<_ProposalView> {
  final _amount = TextEditingController();
  final _notes = TextEditingController();
  final _employment = <String, TextEditingController>{
    for (final key in _employmentKeys) key: TextEditingController(),
  };

  static const _employmentKeys = [
    'selfFullMale',
    'selfFullFemale',
    'selfPartMale',
    'selfPartFemale',
    'wageFullMale',
    'wageFullFemale',
    'wagePartMale',
    'wagePartFemale',
  ];

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    for (final controller in _employment.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _validateAmount(LoanProposalState state, AppLocalizations l10n) {
    final band = state.amountBand;
    if (band == null) return null;
    final value = double.tryParse(_amount.text.trim());
    if (value == null || value == 0) return null;

    final (min, max) = band;
    if (value < min || value > max) {
      return l10n.proposalAmountOutOfRange(
        MoneyText.format(min),
        MoneyText.format(max),
      );
    }
    return null;
  }

  Future<void> _submit(LoanProposalState state) async {
    final amount = double.tryParse(_amount.text.trim()) ?? 0;
    final band = state.amountBand;
    if (band != null && (amount < band.$1 || amount > band.$2)) return;

    final l10n = AppLocalizations.of(context);
    final outcome = await context.read<LoanProposalCubit>().submit(
      proposedAmount: amount,
      employment: {
        for (final entry in _employment.entries)
          entry.key: int.tryParse(entry.value.text.trim()) ?? 0,
      },
      guarantors: const [],
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    );

    if (!mounted) return;
    final message = switch (outcome) {
      EditOutcome.done =>
        state.isEditingQueued
            ? l10n.loanQueuedUpdated
            : l10n.proposalSavedLocally,
      EditOutcome.sending => l10n.outboxCannotChangeSending,
      EditOutcome.uploaded => l10n.outboxCannotChangeUploaded,
      EditOutcome.missing => l10n.outboxDeleted,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: outcome == EditOutcome.done
              ? context.semantics.pending
              : context.semantics.danger,
          duration: const Duration(seconds: 5),
        ),
      );
    await Navigator.of(context).maybePop();
  }

  /// Fills the free-text fields once the queued proposal has loaded.
  void _fillFromQueue(LoanProposalState state) {
    final queued = state.queued;
    if (queued == null) return;
    final amount = queued.proposedAmount;
    _amount.text = amount == amount.roundToDouble()
        ? '${amount.toInt()}'
        : '$amount';
    _notes.text = queued.notes ?? '';
    for (final entry in _employment.entries) {
      final count = queued.employment[entry.key];
      entry.value.text = count == null || count == 0 ? '' : '$count';
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<LoanProposalCubit, LoanProposalState>(
          buildWhen: (a, b) => a.isEditingQueued != b.isEditingQueued,
          builder: (context, state) => Text(
            state.isEditingQueued
                ? l10n.loanEditQueuedTitle
                : l10n.dashboardLoanProposal,
          ),
        ),
      ),
      body: BlocConsumer<LoanProposalCubit, LoanProposalState>(
        listenWhen: (a, b) => a.queued != b.queued && b.queued != null,
        listener: (_, state) => _fillFromQueue(state),
        builder: (context, state) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.groups.isEmpty) {
            return const _NeedsSync();
          }

          final cubit = context.read<LoanProposalCubit>();
          final amountError = _validateAmount(state, l10n);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const _NoEndpointBanner(),
              const SizedBox(height: 16),
              // A queued proposal whose group, member, component or purpose
              // a re-sync removed: the officer has to pick it again.
              for (final item in state.missing) ...[
                Text(
                  l10n.loanQueuedItemMissing(switch (item) {
                    ProposalItem.group => l10n.collectionGroups,
                    ProposalItem.member => l10n.memberLabel,
                    ProposalItem.component => l10n.proposalLoanComponent,
                    ProposalItem.purpose => l10n.proposalPurpose,
                  }),
                  style: TextStyle(fontSize: 13, color: context.semantics.danger),
                ),
                const SizedBox(height: 8),
              ],

              // --- Cascade -------------------------------------------------
              PickerField(
                label: l10n.collectionGroups,
                value: state.group?.name,
                onTap: () async {
                  final group = await showSearchablePicker<GroupRow>(
                    context: context,
                    title: l10n.collectionGroups,
                    items: state.groups,
                    label: (g) => g.name,
                    selected: state.group,
                  );
                  if (group != null) await cubit.selectGroup(group);
                },
              ),
              const SizedBox(height: 16),
              PickerField(
                label: l10n.memberLabel,
                value: state.member?.name,
                // Disabled until a group is chosen — the member list is scoped
                // to the group, exactly as the web screen cascades.
                enabled: state.group != null,
                onTap: () async {
                  final member = await showSearchablePicker<MemberRow>(
                    context: context,
                    title: l10n.memberLabel,
                    items: state.members,
                    label: (m) => m.name,
                    subtitle: (m) => m.code,
                    selected: state.member,
                  );
                  if (member != null) await cubit.selectMember(member);
                },
              ),

              if (state.member != null) ...[
                const SizedBox(height: 16),
                _MemberSummary(state: state),
              ],

              const SizedBox(height: 24),
              PickerField(
                label: l10n.proposalLoanComponent,
                value: state.component?.name,
                onTap: () async {
                  final component =
                      await showSearchablePicker<LoanComponentRow>(
                        context: context,
                        title: l10n.proposalLoanComponent,
                        items: state.components,
                        label: (c) => c.name,
                        subtitle: (c) =>
                            '${MoneyText.format(c.minimumLimit ?? 0)} – '
                            '${MoneyText.format(c.maximumLimit ?? 0)}',
                        selected: state.component,
                      );
                  if (component != null) {
                    cubit.selectComponent(component);
                    setState(() {});
                  }
                },
              ),
              const SizedBox(height: 16),
              PickerField(
                label: l10n.proposalPurpose,
                value: state.purpose?.name,
                onTap: () async {
                  final purpose = await showSearchablePicker<LoanPurposeRow>(
                    context: context,
                    title: l10n.proposalPurpose,
                    items: state.purposes,
                    label: (p) => p.name,
                    selected: state.purpose,
                  );
                  if (purpose != null) cubit.selectPurpose(purpose);
                },
              ),

              const SizedBox(height: 20),
              Text(
                l10n.proposalAmount,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textAlign: TextAlign.right,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  prefixText: '৳  ',
                  errorText: amountError,
                  // The band comes from the selected component, so the officer
                  // sees the real limits rather than a generic hint.
                  helperText: state.amountBand == null
                      ? l10n.proposalSelectComponentFirst
                      : l10n.proposalAmountRange(
                          MoneyText.format(state.amountBand!.$1),
                          MoneyText.format(state.amountBand!.$2),
                        ),
                ),
              ),

              const SizedBox(height: 24),
              _SectionLabel(l10n.proposalEmployment),
              const SizedBox(height: 12),
              _EmploymentGrid(controllers: _employment),

              const SizedBox(height: 24),
              _SectionLabel(l10n.formNotes),
              const SizedBox(height: 8),
              TextField(
                controller: _notes,
                maxLines: 3,
                decoration: InputDecoration(hintText: l10n.formOptional),
              ),

              const SizedBox(height: 28),
              FilledButton(
                onPressed:
                    state.canSubmit &&
                        amountError == null &&
                        (double.tryParse(_amount.text.trim()) ?? 0) > 0
                    ? () => _submit(state)
                    : null,
                child: Text(l10n.actionSubmit),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
  );
}

/// Member context pulled from the local export — savings and existing loans,
/// as the web screen shows above the proposal fields.
class _MemberSummary extends StatelessWidget {
  const _MemberSummary({required this.state});

  final LoanProposalState state;

  @override
  Widget build(BuildContext context) {
    final member = state.member!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              member.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              [
                member.code,
                member.contactNo,
              ].where((s) => s != null && s.isNotEmpty).join(' · '),
              style: TextStyle(
                fontSize: 12,
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const Divider(height: 20),
            _Row(
              label: AppLocalizations.of(context).proposalTotalSavings,
              child: MoneyText(state.totalSavings),
            ),
            const SizedBox(height: 8),
            if (state.memberLoans.isEmpty)
              Text(
                AppLocalizations.of(context).proposalNoExistingLoan,
                style: TextStyle(fontSize: 13, color: context.colors.onSurfaceVariant),
              )
            else
              for (final loan in state.memberLoans)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _Row(
                    label: loan.component,
                    child: MoneyText(
                      loan.due,
                      tone: loan.due < 0 ? MoneyTone.received : MoneyTone.due,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.child});

  final String label;
  final Widget child;

  // Side by side when they fit; otherwise the figure drops below its label.
  // A Row overflowed here on a 320px phone at a 2x font scale.
  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    runSpacing: 2,
    children: [
      Text(
        label,
        style: TextStyle(fontSize: 13, color: context.colors.onSurfaceVariant),
      ),
      child,
    ],
  );
}

/// The eight employment counts from the web screen: self/wage employed ×
/// full/part time × male/female.
class _EmploymentGrid extends StatelessWidget {
  const _EmploymentGrid({required this.controllers});

  final Map<String, TextEditingController> controllers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = [
      (l10n.proposalSelfFull, 'selfFullMale', 'selfFullFemale'),
      (l10n.proposalSelfPart, 'selfPartMale', 'selfPartFemale'),
      (l10n.proposalWageFull, 'wageFullMale', 'wageFullFemale'),
      (l10n.proposalWagePart, 'wagePartMale', 'wagePartFemale'),
    ];

    return Column(
      children: [
        for (final (label, maleKey, femaleKey) in rows) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: _CountField(
                        hint: l10n.proposalMale,
                        controller: controllers[maleKey]!,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _CountField(
                        hint: l10n.proposalFemale,
                        controller: controllers[femaleKey]!,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CountField extends StatelessWidget {
  const _CountField({required this.hint, required this.controller});

  final String hint;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: InputDecoration(hintText: hint),
  );
}

class _NoEndpointBanner extends StatelessWidget {
  const _NoEndpointBanner();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: context.semantics.pending.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: context.semantics.pending.withValues(alpha: 0.3)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline, size: 18, color: context.semantics.pending),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            AppLocalizations.of(context).proposalNoEndpoint,
            style: TextStyle(
              fontSize: 12,
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    ),
  );
}

class _NeedsSync extends StatelessWidget {
  const _NeedsSync();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(
        AppLocalizations.of(context).proposalSyncFirst,
        textAlign: TextAlign.center,
        style: TextStyle(color: context.colors.onSurfaceVariant),
      ),
    ),
  );
}
