import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/router/router.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/collection_dao.dart';
import '../../../../core/database/daos/sync_dao.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/working_date_service.dart';

/// A card representing a group, showing member completion progress and linking
/// to the group's collection sheet.
class GroupCard extends StatefulWidget {
  const GroupCard({
    super.key,
    required this.group,
    required this.registerId,
  });

  final GroupRow group;
  final int registerId;

  @override
  State<GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<GroupCard> {
  late Stream<List<MemberRow>> _membersStream;
  late Stream<Map<int, CollectionRow>> _collectionsStream;
  late final WorkingDateService _workingDate;

  @override
  void initState() {
    super.initState();
    _workingDate = getIt<WorkingDateService>();
    _initData();
    _workingDate.addListener(_onDateChanged);
  }

  void _initData() {
    _membersStream = getIt<SyncDao>().watchMembersInGroup(widget.group.id);
    _collectionsStream = getIt<CollectionDao>().watchGroupCollections(
      groupId: widget.group.id,
      workingDate: _workingDate.current,
    );
  }

  void _onDateChanged() {
    if (!mounted) return;
    setState(() {
      _collectionsStream = getIt<CollectionDao>().watchGroupCollections(
        groupId: widget.group.id,
        workingDate: _workingDate.current,
      );
    });
  }

  @override
  void didUpdateWidget(GroupCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.group.id != widget.group.id) {
      _initData();
    }
  }

  @override
  void dispose() {
    _workingDate.removeListener(_onDateChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.colors.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => context.pushNamed(
              AppRoutes.collectionSheet.name,
              pathParameters: {
                'registerId': '${widget.registerId}',
                'groupId': '${widget.group.id}',
              },
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.group.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: context.colors.onSurface,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  StreamBuilder<List<MemberRow>>(
                    stream: _membersStream,
                    builder: (context, memberSnapshot) {
                      final total = memberSnapshot.data?.length ?? 0;

                      return StreamBuilder<Map<int, CollectionRow>>(
                        stream: _collectionsStream,
                        builder: (context, collectionSnapshot) {
                          final done = collectionSnapshot.data?.length ?? 0;
                          final ratio = total == 0 ? 0.0 : done / total;
                          final isAllDone = done == total && total > 0;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l10n.collectionProgress(done, total),
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                      color: isAllDone
                                          ? context.semantics.success
                                          : context.colors.onSurfaceVariant,
                                    ),
                                  ),
                                  if (total > 0)
                                    Text(
                                      '${(ratio * 100).toInt()}%',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: isAllDone
                                            ? context.semantics.success
                                            : context.colors.primary,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 6,
                                  backgroundColor:
                                      context.colors.outlineVariant,
                                  valueColor: AlwaysStoppedAnimation(
                                    isAllDone
                                        ? context.semantics.success
                                        : context.colors.primary,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
