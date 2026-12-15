import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/submission_dao.dart';
import '../../../../core/database/daos/sync_dao.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/working_date_service.dart';
import '../../../../core/utils/app_date.dart';
import '../../../../core/utils/bengali_transliterator.dart';
import '../../../../core/widgets/searchable_picker.dart';
import '../../../authentication/domain/entities/officer.dart';
import '../../../authentication/presentation/cubit/auth_cubit.dart';
import '../../data/models/member_dropdowns.dart';
import '../../data/services/bd_nid_ocr_service.dart';
import '../../domain/entities/member_entry_payload.dart';
import '../../domain/entities/member_form.dart';
import '../../domain/entities/member_validation.dart';
import '../../domain/entities/member_vocabularies.dart';
import '../../domain/entities/nid_ocr_data.dart';
import '../../domain/services/nid_ocr_service.dart';
import '../../domain/usecases/fetch_member_lookups_usecase.dart';
import '../../domain/usecases/submit_member_usecase.dart';
import '../widgets/member_field.dart';
import '../widgets/member_inputs.dart';
import '../widgets/member_nav_bar.dart';
import '../widgets/member_photos_section.dart';
import '../widgets/member_step_tabs.dart';

/// The five screens an officer fills in to admit a member.
///
/// The form state lives in one [MemberFormValues] rather than in a dozen maps
/// keyed by field name, the rules live in [MemberFormValidator] and the wire
/// shape in [MemberEntryPayload]. This widget is left with layout, input
/// plumbing and the decisions that are genuinely the UI's — which step is on
/// screen, and where to put the officer after a refused save.
class MemberEntryScreen extends StatefulWidget {
  const MemberEntryScreen({super.key, this.outboxId});

  /// Set when editing a member still waiting in the upload queue (opened from
  /// the Sync screen). The form is filled from the queued entry, and saving
  /// updates or clears that entry rather than queueing a second one.
  final int? outboxId;

  @override
  State<MemberEntryScreen> createState() => _MemberEntryScreenState();
}

class _MemberEntryScreenState extends State<MemberEntryScreen> {
  /// Resolved per screen rather than injected once: the geo cascade it caches
  /// has to die with the form, or the next member gets yesterday's districts.
  late final FetchMemberLookupsUsecase _lookups =
      getIt<FetchMemberLookupsUsecase>();
  final _submitMember = getIt<SubmitMemberUsecase>();
  final _syncDao = getIt<SyncDao>();
  final _submissions = getIt<SubmissionDao>();
  late final NidOcrService _nidOcr = getIt.isRegistered<NidOcrService>()
      ? getIt<NidOcrService>()
      : BdNidOcrService();

  static final _digitsOnly = FilteringTextInputFormatter.digitsOnly;

  /// Every free-text field on the form. Controllers drive the widgets; the
  /// text is mirrored into [MemberFormValues] on each keystroke so the payload
  /// and the validator read one value rather than reaching into widgets.
  final Map<MemberTextField, TextEditingController> _controllers = {};

  /// The two dates and the age are never typed — the first two are picked and
  /// the third is derived — so they are display-only and deliberately not
  /// [MemberTextField]s. `MemberDateField` is where the values themselves live.
  final _admissionDate = TextEditingController();
  final _dateOfBirth = TextEditingController();
  final _age = TextEditingController();
  final _scrollController = ScrollController();

  MemberFormValues _form = MemberFormValues.empty;
  MemberStep _step = MemberStep.values.first;
  bool _submitting = false;

  NidScanStatus _nidScanStatus = NidScanStatus.idle;
  List<String> _ocrExtractedLabels = const [];
  int _ocrRunToken = 0;
  final Set<MemberTextField> _manualTextEdits = {};
  bool _manualDobEdit = false;
  bool _manualGenderEdit = false;
  String? _pendingOcrGenderCode;

  List<GroupRow> _groups = const [];

  /// Lookup tables for the form, keyed by category. Fetched once on entry; an
  /// empty map means the server was unreachable and the form stays bookable
  /// offline (location IDs simply won't be sent).
  Map<String, List<MemberDropdownOption>> _dropdowns = const {};

  /// True after a submit refused for a missing present-address location, so the
  /// cascade can flag the first gap.
  bool _locationError = false;
  bool _showGroupError = false;
  bool _loadingLookups = true;

  TextEditingController _ctrl(MemberTextField field) =>
      _controllers.putIfAbsent(field, () => TextEditingController());

  /// The controller carrying the display text for a picked date.
  TextEditingController _dateCtrl(MemberDateField field) =>
      switch (field) {
        MemberDateField.admissionDate => _admissionDate,
        MemberDateField.dateOfBirth => _dateOfBirth,
      };

  AppLocalizations get l10n => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    // The admission date is always the current transaction date and cannot be
    // changed by the officer — it is prefilled here so it is visible from the
    // first frame.
    final workingDate = getIt<WorkingDateService>();
    _adoptWorkingDate(workingDate.current);
    // A cold start adopts the backend transaction date in the background (see
    // AuthRepositoryImpl._refreshSession), so it can land a moment after this
    // screen is built. Re-read the date whenever it changes.
    workingDate.addListener(_onWorkingDateChanged);
    _adoptOfficer(getIt<AuthCubit>().officer);
    _initServerTransactionDate();
    if (_isEditingQueued) {
      _loadQueued();
    } else {
      _loadGroups();
      _loadLookups();
    }
  }

  bool get _isEditingQueued => widget.outboxId != null;

  /// The queued entry's own working date, when editing one: a member queued
  /// yesterday stays admitted yesterday.
  DateTime? _queuedWorkingDate;

  /// Loads the groups and lookups the form needs, then fills it from the
  /// queued entry. Lookups may fail offline; the form opens anyway.
  Future<void> _loadQueued() async {
    final row = await _submissions.queuedById(widget.outboxId!);
    await Future.wait([_loadGroups(), _loadLookups()]);
    if (!mounted || row == null) return;

    final Map<String, dynamic> json;
    try {
      json = jsonDecode(row.payloadJson) as Map<String, dynamic>;
    } catch (_) {
      return;
    }

    final queued = MemberFormValues.fromPayload(
      json,
      groups: _groups,
      lookups: _dropdowns,
    );
    setState(() => _applyQueued(queued, row.workingDate));

    if (queued.missingPhotos.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).memberPhotoMissing)),
      );
    }
  }

  /// Fills the form with exactly what was queued, replacing whatever the screen
  /// had pre-filled (server defaults, the officer as authorized person).
  void _applyQueued(QueuedMemberForm queued, DateTime workingDate) {
    final values = queued.values;

    _form = values;
    for (final field in MemberTextField.values) {
      _ctrl(field).text = values.text[field] ?? '';
    }

    _queuedWorkingDate = workingDate;
    _adoptWorkingDate(workingDate);
    final dob = values.dateOfBirth;
    _dateCtrl(MemberDateField.dateOfBirth).text =
        dob == null ? '' : AppDate.display(dob);
    _refreshAge();
  }

  Future<void> _initServerTransactionDate() async {
    final workingDate = getIt<WorkingDateService>();
    if (workingDate.serverTransactionDate != null) {
      _adoptWorkingDate(workingDate.serverTransactionDate!);
      return;
    }
    final stored = await _syncDao.getServerTransactionDate();
    if (stored != null && mounted) {
      await workingDate.setServerTransactionDate(stored);
      _adoptWorkingDate(stored);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _adoptOfficer(context.read<AuthCubit>().officer);
  }

  void _adoptOfficer(Officer? officer) {
    if (officer != null && _form.authorizedPerson == null) {
      _form = _form.copyWith(
        lookups: {
          ..._form.lookups,
          MemberLookup.authorizedPerson: MemberDropdownOption(
            value: officer.employeeId,
            text: officer.name,
          ),
        },
      );
    }
  }

  @override
  void dispose() {
    _ocrRunToken++;
    unawaited(_nidOcr.dispose());
    getIt<WorkingDateService>().removeListener(_onWorkingDateChanged);
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _admissionDate.dispose();
    _dateOfBirth.dispose();
    _age.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onWorkingDateChanged() {
    if (!mounted) return;
    setState(() => _adoptWorkingDate(getIt<WorkingDateService>().current));
  }

  void _adoptWorkingDate(DateTime workingDate) {
    _form = _form.copyWith(
      dates: {..._form.dates, MemberDateField.admissionDate: workingDate},
    );
    _dateCtrl(MemberDateField.admissionDate).text =
        AppDate.display(workingDate);
    _refreshAge();
  }

  Future<void> _loadGroups() async {
    var groups = await _syncDao.allGroups();
    if (groups.isEmpty) {
      final options =
          _dropdowns['group'] ?? _dropdowns['groups'] ?? const [];
      if (options.isNotEmpty) {
        groups = options
            .map(
              (o) => GroupRow(
                id: o.value,
                registerId: 0,
                name: o.text,
              ),
            )
            .toList();
      }
    }
    if (mounted) setState(() => _groups = groups);
  }

  // --- Form state ----------------------------------------------------------

  void _setText(MemberTextField field, String value, {bool manual = true}) {
    // Deliberately no setState: the controller has already repainted the field
    // it belongs to, and nothing else on screen reads this text until a
    // validation or a submit does.
    if (manual) _manualTextEdits.add(field);
    _form = _form.copyWith(text: {..._form.text, field: value});
  }

  void _setLocation(
    MemberAddressSide side,
    MemberLocationLevel level,
    MemberDropdownOption option,
  ) {
    // Picking a new district invalidates the upazila, union and village that
    // belonged to the old one, so the whole tail of the chain is dropped here
    // rather than left to send an upazila from a different district.
    final next = Map<MemberAddressSlot, MemberDropdownOption>.from(
      _form.locations,
    );
    for (final below in MemberLocationLevel.values) {
      if (below.index <= level.index) continue;
      next.remove(MemberAddressSlot(side, below));
    }
    next[MemberAddressSlot(side, level)] = option;

    setState(() => _form = _form.copyWith(locations: next));
  }

  void _setLookup(MemberLookup lookup, MemberDropdownOption? option) {
    setState(() {
      _form = option == null
          ? _form
          : _form.copyWith(lookups: {..._form.lookups, lookup: option});
    });
  }

  void _setFile(MemberFileField field, String? path) {
    final isNid =
        field == MemberFileField.nidFrontImg ||
        field == MemberFileField.nidBackImg;

    setState(() {
      final next = Map<MemberFileField, String>.from(_form.files);
      if (path == null) {
        next.remove(field);
      } else {
        next[field] = path;
      }
      _form = _form.copyWith(files: next);

      if (isNid && path == null) {
        _ocrRunToken++;
        final hasAnyNid =
            next.containsKey(MemberFileField.nidFrontImg) ||
            next.containsKey(MemberFileField.nidBackImg);
        if (!hasAnyNid) {
          _nidScanStatus = NidScanStatus.idle;
          _ocrExtractedLabels = const [];
        }
      }
    });

    if (isNid && path != null) {
      unawaited(_runNidOcr(overwriteManual: false));
    }
  }

  Future<void> _runNidOcr({required bool overwriteManual}) async {
    final frontPath = _form.files[MemberFileField.nidFrontImg];
    final backPath = _form.files[MemberFileField.nidBackImg];
    if (frontPath == null && backPath == null) return;

    final frontSupported =
        frontPath != null && BdNidOcrService.isSupportedImagePath(frontPath);
    final backSupported =
        backPath != null && BdNidOcrService.isSupportedImagePath(backPath);
    if (!frontSupported && !backSupported) {
      if (mounted) {
        setState(() {
          _nidScanStatus = NidScanStatus.pdfOnly;
          _ocrExtractedLabels = const [];
        });
      }
      return;
    }

    final token = ++_ocrRunToken;
    if (mounted) {
      setState(() => _nidScanStatus = NidScanStatus.scanning);
    }

    try {
      final data = await _nidOcr.scan(
        frontImage: frontSupported ? File(frontPath) : null,
        backImage: backSupported ? File(backPath) : null,
      );
      if (!mounted || token != _ocrRunToken) return;

      if (!data.hasAnyField) {
        setState(() {
          _nidScanStatus = NidScanStatus.empty;
          _ocrExtractedLabels = const [];
        });
        return;
      }

      _applyNidOcrData(data, overwriteManual: overwriteManual);
    } catch (e, st) {
      debugPrint('NID OCR failed: $e\n$st');
      if (!mounted || token != _ocrRunToken) return;
      setState(() {
        _nidScanStatus = NidScanStatus.failed;
        _ocrExtractedLabels = const [];
      });
    }
  }

  void _applyNidOcrData(NidOcrData data, {required bool overwriteManual}) {
    final filledLabels = <String>[];

    void applyText(MemberTextField field, String? value, String label) {
      if (value == null || value.trim().isEmpty) return;
      final trimmed = value.trim();
      final existing = (_form.text[field] ?? '').trim();
      final canOverwrite =
          overwriteManual ||
          existing.isEmpty ||
          !_manualTextEdits.contains(field);
      if (!canOverwrite) return;

      if (overwriteManual) _manualTextEdits.remove(field);
      _ctrl(field).text = trimmed;
      _setText(field, trimmed, manual: false);
      filledLabels.add(label);
    }

    setState(() {
      // An OCR service may hand back Bangla-script names even when the mapper
      // normally romanises them; the textboxes should always hold English.
      applyText(
        MemberTextField.memberName,
        BengaliTransliterator.toEnglish(data.memberName),
        l10n.formMemberName,
      );
      applyText(
        MemberTextField.fatherName,
        BengaliTransliterator.toEnglish(data.fatherName),
        l10n.formFatherName,
      );
      applyText(
        MemberTextField.motherName,
        BengaliTransliterator.toEnglish(data.motherName),
        l10n.formMotherName,
      );

      if (data.dateOfBirth != null) {
        final dob = data.dateOfBirth!;
        final canOverwriteDob =
            overwriteManual || !_manualDobEdit || _form.dateOfBirth == null;
        if (canOverwriteDob) {
          if (overwriteManual) _manualDobEdit = false;
          _form = _form.copyWith(
            dates: {..._form.dates, MemberDateField.dateOfBirth: dob},
          );
          _dateCtrl(MemberDateField.dateOfBirth).text = AppDate.display(dob);
          _refreshAge();
          filledLabels.add(l10n.formDateOfBirth);
        }
      }

      if (data.genderCode != null) {
        final option = _genderOptionForCode(data.genderCode!);
        final canOverwriteGender =
            overwriteManual || !_manualGenderEdit || _form.gender == null;
        if (canOverwriteGender) {
          if (overwriteManual) _manualGenderEdit = false;
          if (option != null) {
            _form = _form.copyWith(gender: option);
            _pendingOcrGenderCode = null;
            filledLabels.add(l10n.memberGender);
          } else {
            // Lookups may still be loading when OCR finishes on opening.
            _pendingOcrGenderCode = data.genderCode;
            filledLabels.add(l10n.memberGender);
          }
        }
      }

      applyText(MemberTextField.nationalId, data.nationalId, l10n.memberNationalId);
      applyText(MemberTextField.smartCard, data.smartCard, l10n.memberSmartCard);

      _ocrExtractedLabels = filledLabels;
      _nidScanStatus =
          filledLabels.isEmpty ? NidScanStatus.empty : NidScanStatus.success;
    });
  }

  MemberDropdownOption? _genderOptionForCode(String code) {
    final target = code.toUpperCase();
    for (final option in _genderOptions) {
      if (option.wireCode.toUpperCase() == target) return option;
    }
    return null;
  }

  /// Keeps the derived age in step with its input — the date of birth and the
  /// transaction date it is measured against.
  void _refreshAge() {
    final admitted = _form.dates[MemberDateField.admissionDate];
    final age = admitted == null ? null : _form.ageInYears(admitted);
    final text = age == null ? '' : '$age';
    if (_age.text != text) _age.text = text;
  }

  // --- Lookups -------------------------------------------------------------

  /// Fetches the lookup tables once on entry. Also pre-selects the logged-in
  /// officer as the authorized person, applies whatever defaults the server
  /// marked `selected: true`, and fills the fee and country fields from the
  /// backend's own values — nothing here is hardcoded.
  Future<void> _loadLookups() async {
    final result = await _lookups();
    if (!mounted) return;

    result.match(
      // Unreachable server: the form stays bookable, it just cannot offer a
      // location chain or a fee default. No error is shown, because there is
      // nothing the officer can do about it here.
      (_) => setState(() => _loadingLookups = false),
      (data) {
        setState(() {
        _loadingLookups = false;
        _dropdowns = data.categories;

        final officer = context.read<AuthCubit>().officer;
        if (officer != null) {
          _form = _form.copyWith(
            lookups: {
              ..._form.lookups,
              MemberLookup.authorizedPerson: MemberDropdownOption(
                value: officer.employeeId,
                text: officer.name,
              ),
            },
          );
        }

        for (final lookup in const [
          MemberLookup.occupation,
          MemberLookup.academicQualification,
          MemberLookup.referenceMember,
          MemberLookup.remarks,
        ]) {
          final option = _defaultOption(
            data.categories[lookup.name] ?? const [],
          );
          if (option != null) _setLookupSilently(lookup, option);
        }

        if (_form.maritalStatus == null) {
          final maritalDefault =
              _defaultOption(data.categories['maritalStatus'] ?? const []);
          if (maritalDefault != null) {
            _form = _form.copyWith(maritalStatus: maritalDefault);
          }
        }
        if (_form.gender == null || _pendingOcrGenderCode != null) {
          final ocrGender = _pendingOcrGenderCode != null && !_manualGenderEdit
              ? _genderOptionForCode(_pendingOcrGenderCode!)
              : null;
          final genderDefault = ocrGender ??
              (_form.gender == null
                  ? _defaultOption(data.categories['gender'] ?? const [])
                  : null);
          if (genderDefault != null) {
            _form = _form.copyWith(gender: genderDefault);
            _pendingOcrGenderCode = null;
          }
        }

        // Fee and saving-target defaults straight off the backend. Only values
        // the server actually sent are applied, and only where the officer has
        // not already typed — a default must never overwrite real entry.
        void fill(MemberTextField field, int? value) {
          if (value == null) return;
          if ((_form.text[field] ?? '').trim().isNotEmpty) return;
          _ctrl(field).text = '$value';
          _setText(field, '$value');
        }

        fill(MemberTextField.admissionFee, data.defaults.admissionFee);
        fill(MemberTextField.passbookFee, data.defaults.passbookFee);
        fill(
          MemberTextField.compulsorySavingsTarget,
          data.defaults.securitySavingTarget,
        );
        fill(
          MemberTextField.volunteerSavingsTarget,
          data.defaults.volunteerSavingTarget,
        );

        // Country is a given, not a choice: it is filled from the server's own
        // default, held on both sides, and shown read-only in the address step.
        final country = _defaultOption(
          data.categories['country'] ?? const [],
          preferValue: data.defaults.presentCountryId,
        );
        if (country != null) {
          _form = _form.copyWith(
            locations: {
              ..._form.locations,
              const MemberAddressSlot(
                MemberAddressSide.present,
                MemberLocationLevel.country,
              ): country,
              const MemberAddressSlot(
                MemberAddressSide.permanent,
                MemberLocationLevel.country,
              ): country,
            },
          );
        }
      });
      _loadGroups();
    },
  );
}

  void _setLookupSilently(MemberLookup lookup, MemberDropdownOption option) {
    _form = _form.copyWith(
      lookups: {..._form.lookups, lookup: option},
    );
  }

  /// The single default option for a dropdown list: the one the server flags
  /// `selected: true`, else the entry with [preferValue], else — when the list
  /// has exactly one entry — that entry. Null when there is no signal.
  MemberDropdownOption? _defaultOption(
    List<MemberDropdownOption> options, {
    int? preferValue,
  }) {
    for (final option in options) {
      if (option.selected) return option;
    }
    if (preferValue != null) {
      for (final option in options) {
        if (option.value == preferValue) return option;
      }
    }
    if (options.length == 1) return options.first;
    return null;
  }

  // --- Input ---------------------------------------------------------------

  Future<void> _pickDate(
    MemberDateField field, {
    bool isBirthDate = false,
  }) async {
    final now = DateTime.now();
    final refDate = _form.dates[MemberDateField.admissionDate] ?? now;

    DateTime firstDate;
    DateTime lastDate;
    DateTime initial;

    if (isBirthDate) {
      // Age between 22 and 48:
      // Minimum DOB (age 48): 49 years ago + 1 day
      firstDate = DateTime(refDate.year - 49, refDate.month, refDate.day + 1);
      // Maximum DOB (age 22): 22 years ago
      lastDate = DateTime(refDate.year - 22, refDate.month, refDate.day);
      initial = _form.dates[field] ??
          DateTime(refDate.year - 30, refDate.month, refDate.day);
      if (initial.isBefore(firstDate)) initial = firstDate;
      if (initial.isAfter(lastDate)) initial = lastDate;
    } else {
      firstDate = DateTime(now.year - 5);
      lastDate = now;
      initial = _form.dates[field] ?? now;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked == null) return;
    setState(() {
      if (field == MemberDateField.dateOfBirth) _manualDobEdit = true;
      _form = _form.copyWith(dates: {..._form.dates, field: picked});
      _dateCtrl(field).text = AppDate.display(picked);
      _refreshAge();
    });
  }

  Future<void> _capture(MemberFileField field) async {
    try {
      final shot = await ImagePicker().pickImage(
        source: ImageSource.camera,
        // A modern phone sensor produces a 4000px file the server has no use
        // for, and a slow one over a village connection. Downscaled at capture
        // rather than at upload, because by upload time the officer is walking
        // back to the member.
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (shot == null || !mounted) return;
      _setFile(field, shot.path);
    } catch (_) {
      // No camera, permission refused, or the device is out of space. The
      // officer can still attach an existing file, so this is a message and not
      // a dead end.
      _toast(l10n.memberCaptureFailed, context.semantics.danger);
    }
  }

  Future<void> _pickFile(MemberFileField field) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf', 'webp'],
    );
    if (result == null || result.files.isEmpty) return;

    final picked = result.files.single;
    final path = picked.path;
    if (path == null) {
      if (!mounted) return;
      _toast(l10n.memberFileReadError, context.semantics.danger);
      return;
    }
    _setFile(field, path);
  }

  void _toast(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  // --- Validation ----------------------------------------------------------

  /// The rules, grouped by the step that owns the offending field.
  Map<MemberStep, List<MemberViolation>> _violations() =>
      MemberFormValidator.validate(
        _form,
        lookupsLoaded: _dropdowns.isNotEmpty,
      );

  Set<MemberStep> get _flaggedSteps => {
        for (final entry in _violations().entries)
          if (entry.value.isNotEmpty) entry.key,
      };

  /// A [MemberViolation] as a sentence in the officer's language. The domain
  /// knows *what* is wrong; only this can know how to say it.
  String _describe(MemberViolation violation) {
    if (violation.field == MemberField.locationChain) {
      return l10n.formEnterField(
        _locationLabel(violation.missingLevel ?? MemberLocationLevel.division),
      );
    }

    final label = _fieldLabel(violation.field);
    return switch (violation.rule) {
      MemberRule.required => l10n.formEnterField(label),
      MemberRule.digitCount => '$label: ${_digitHint(violation.field)}',
      MemberRule.phoneLength => '$label: ${_phoneLengthHint(violation.field)}',
      MemberRule.phonePrefix => '$label: ${l10n.formContactStart01}',
      MemberRule.ageRange => '$label: ${l10n.formAgeBetween22And48}',
    };
  }

  String _fieldLabel(MemberField field) => switch (field) {
        MemberField.memberName => l10n.formMemberName,
        MemberField.fatherName => l10n.formFatherName,
        MemberField.motherName => l10n.formMotherName,
        MemberField.maritalStatus => l10n.formMaritalStatus,
        MemberField.gender => l10n.memberGender,
        MemberField.dateOfBirth => l10n.formDateOfBirth,
        MemberField.group => l10n.memberGroup,
        MemberField.contactNo => l10n.formContactNumber,
        MemberField.mobileNumber => l10n.memberMobileNumber,
        MemberField.nationalId => l10n.memberNationalId,
        MemberField.smartCard => l10n.memberSmartCard,
        MemberField.birthCertificateNo => l10n.formBirthCertificate,
        MemberField.locationChain => l10n.formPresentAddress,
        MemberField.initialSavingAmount => l10n.memberInitialSavingsAmount,
      };

  String _digitHint(MemberField field) => switch (field) {
        MemberField.smartCard => l10n.formSmartCardLength,
        MemberField.birthCertificateNo => l10n.formBirthCertificateLength,
        _ => l10n.formNidLength,
      };

  String _phoneLengthHint(MemberField field) =>
      field == MemberField.mobileNumber ? l10n.formMobileLength : l10n.formContactFormat;

  String _locationLabel(MemberLocationLevel level) => switch (level) {
        MemberLocationLevel.country => l10n.memberCountry,
        MemberLocationLevel.division => l10n.memberDivision,
        MemberLocationLevel.district => l10n.memberDistrict,
        MemberLocationLevel.upazila => l10n.memberUpazilla,
        MemberLocationLevel.union => l10n.memberUnion,
        MemberLocationLevel.village => l10n.memberVillage,
      };

  // --- Submit --------------------------------------------------------------

  Future<void> _submit() async {
    final violations = _violations();
    final messages = [
      for (final list in violations.values) ...list.map(_describe),
    ];

    if (messages.isNotEmpty) {
      // Send the officer to the step that needs them rather than leaving the
      // error on a screen they have already scrolled past.
      final worst = MemberFormValidator.firstBadStep(violations);
      setState(() {
        _showGroupError = _form.group == null;
        _locationError = _dropdowns.isNotEmpty && _form.firstMissingPresentLevel != null;
        if (worst != null) _step = worst;
      });
      _scrollToTop();
      _toast(
        messages.take(5).join('\n'),
        context.semantics.danger,
      );
      return;
    }

    setState(() => _submitting = true);

    final officer = context.read<AuthCubit>().officer;
    final workingDateService = getIt<WorkingDateService>();
    final serverDate =
        _queuedWorkingDate ??
        workingDateService.serverTransactionDate ??
        workingDateService.current;
    final payload = MemberEntryPayload.fromForm(
      _form,
      fallbackEmployeeId: officer?.employeeId,
      fallbackOfficeId: officer?.officeId,
      serverTransactionDate: serverDate,
    );

    final result = await _submitMember(payload, outboxId: widget.outboxId);
    if (!mounted) return;

    switch (result) {
      case MemberCreated(:final memberName):
        _toast(l10n.memberCreatedSuccess(memberName), context.semantics.success);
        await Navigator.of(context).maybePop();
      case MemberQueuedLocally():
        _toast(
          _isEditingQueued ? l10n.memberQueuedUpdated : l10n.memberSavedLocally,
          context.semantics.pending,
        );
        await Navigator.of(context).maybePop();
      case MemberQueueChangeRefused():
        // The queued entry moved on (being sent, already uploaded, gone) while
        // the form was open, so nothing was written.
        setState(() => _submitting = false);
        _toast(l10n.outboxCannotChangeSending, context.semantics.danger);
      case MemberRejected(:final message):
        // A definite answer from the server. The form stays open so the officer
        // can act on its wording.
        setState(() => _submitting = false);
        _toast(message, context.semantics.danger);
    }
  }

  /// Checks the step on screen before moving on, so a problem surfaces next to
  /// the field that caused it rather than as a blanket refusal on the last step.
  void _next() {
    final problems = _violations()[_step] ?? const [];
    if (problems.isEmpty) {
      _goTo(MemberStep.values[_step.index + 1]);
      return;
    }

    setState(() {
      _showGroupError = _step == MemberStep.member && _form.group == null;
      _locationError = _step == MemberStep.address &&
          _dropdowns.isNotEmpty &&
          _form.firstMissingPresentLevel != null;
    });
    _scrollToTop();
    _toast(problems.take(3).map(_describe).join('\n'), context.semantics.danger);
  }

  void _goTo(MemberStep step) {
    FocusScope.of(context).unfocus();
    setState(() {
      _step = step;
      // A step chosen deliberately should show its state honestly, and a stale
      // flag on a step the officer never failed is a lie.
      _showGroupError = false;
      _locationError = false;
    });
    _scrollToTop();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  // --- Build ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditingQueued
              ? l10n.memberEditQueuedTitle
              : l10n.memberCreateTitle,
        ),
      ),
      body: _loadingLookups && _dropdowns.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [context.colors.primaryContainer, context.colors.surfaceContainer],
                ),
              ),
              child: Column(
                children: [
                  MemberStepTabs(
                    current: _step,
                    onSelect: _goTo,
                    flagged: _flaggedSteps,
                    enabled: !_submitting,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1100),
                          child: Form(
                            key: _formKey,
                            child: _currentStep(),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Pinned, so Back and Next are in the same place on every
                  // step instead of behind a screenful of fields.
                  MemberNavBar(
                    onBack: () => _goTo(MemberStep.values[_step.index - 1]),
                    onNext: _next,
                    onSubmit: _submit,
                    isFirst: _step == MemberStep.values.first,
                    isLast: _step == MemberStep.values.last,
                    busy: _submitting,
                  ),
                ],
              ),
            ),
    );
  }

  final _formKey = GlobalKey<FormState>();

  Widget _currentStep() => switch (_step) {
        MemberStep.member => _memberStep(),
        MemberStep.contact => _contactStep(),
        MemberStep.address => _addressStep(),
        MemberStep.images => _imagesStep(),
        MemberStep.other => _otherStep(),
      };

  Widget _memberStep() {
    return MemberFieldGrid(
      children: [
        MemberDateInput(
          label: l10n.formAdmissionDate,
          controller: _admissionDate,
          icon: Icons.calendar_today_outlined,
          onTap: () {},
          locked: true,
        ),
        MemberPickerInput(
          label: l10n.memberAuthorizedPerson,
          value: _keptLabel(_form.authorizedPerson),
          onTap: () => _chooseLookup(
            MemberLookup.authorizedPerson,
            l10n.memberAuthorizedPerson,
          ),
        ),
        MemberPickerInput(
          label: l10n.memberGroup,
          value: _form.group?.name,
          required: true,
          errorText:
              _showGroupError && _form.group == null ? l10n.memberSelectGroup : null,
          onTap: () async {
            if (_groups.isEmpty) {
              await _loadGroups();
              if (!mounted) return;
            }
            if (_groups.isEmpty) {
              _toast(l10n.syncNoRegisters, context.semantics.pending);
              return;
            }
            final group = await showSearchablePicker<GroupRow>(
              context: context,
              title: l10n.memberGroup,
              items: _groups,
              label: (g) => g.name,
              selected: _form.group,
            );
            if (group != null && mounted) {
              setState(() => _form = _form.copyWith(group: group));
            }
          },
        ),
        MemberTextInput(
          label: l10n.formMemberName,
          controller: _ctrl(MemberTextField.memberName),
          icon: Icons.person,
          required: true,
          onChanged: (v) => _setText(MemberTextField.memberName, v),
        ),
        MemberTextInput(
          label: l10n.formFatherName,
          controller: _ctrl(MemberTextField.fatherName),
          icon: Icons.person_outline,
          required: true,
          onChanged: (v) => _setText(MemberTextField.fatherName, v),
        ),
        MemberTextInput(
          label: l10n.formMotherName,
          controller: _ctrl(MemberTextField.motherName),
          icon: Icons.person_outline,
          required: true,
          onChanged: (v) => _setText(MemberTextField.motherName, v),
        ),
        _maritalRow(),
        MemberSelectInput<MemberDropdownOption>(
          label: l10n.memberGender,
          value: _genderOptions
              .where((o) =>
                  o == _form.gender ||
                  o.wireCode.toUpperCase() ==
                      _form.gender?.wireCode.toUpperCase())
              .firstOrNull,
          options: _genderOptions,
          labelOf: _genderLabel,
          icon: Icons.people_outline,
          required: true,
          onChanged: (v) => setState(() {
            _manualGenderEdit = true;
            _pendingOcrGenderCode = null;
            _form = _form.copyWith(gender: v);
          }),
        ),
        _dobAgeRow(),
      ],
    );
  }

  Widget _contactStep() {
    return MemberFieldGrid(
      children: [
        _digitsField(
          label: l10n.memberNationalId,
          field: MemberTextField.nationalId,
          rule: MemberField.nationalId,
          icon: Icons.badge_outlined,
        ),
        _digitsField(
          label: l10n.memberSmartCard,
          field: MemberTextField.smartCard,
          rule: MemberField.smartCard,
          icon: Icons.credit_card,
        ),
        _digitsField(
          label: l10n.formBirthCertificate,
          field: MemberTextField.birthCertificateNo,
          rule: MemberField.birthCertificateNo,
          icon: Icons.description_outlined,
        ),
        MemberTextInput(
          label: l10n.memberTinCertificate,
          controller: _ctrl(MemberTextField.tinCertificate),
          icon: Icons.receipt_long_outlined,
          onChanged: (v) => _setText(MemberTextField.tinCertificate, v),
        ),
        _phoneField(
          label: l10n.formContactNumber,
          field: MemberTextField.contactNo,
          rule: MemberField.contactNo,
          icon: Icons.phone_outlined,
          required: true,
        ),
        _phoneField(
          label: l10n.memberMobileNumber,
          field: MemberTextField.mobileNumber,
          rule: MemberField.mobileNumber,
          icon: Icons.phone_android,
        ),
      ],
    );
  }

  Widget _addressStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MemberSubTitle(l10n.formPresentAddress),
        MemberFieldGrid(
          children: [
            // Country is a given — the server's own default, shown so the
            // officer can see it without being able to get it wrong.
            MemberReadOnlyValue(
              label: l10n.memberCountry,
              value: _form.locationAt(
                MemberAddressSide.present,
                MemberLocationLevel.country,
              )?.text ??
                  '—',
              icon: Icons.public,
            ),
            ..._cascade(MemberAddressSide.present),
          ],
        ),
        const SizedBox(height: 8),
        MemberToggleTile(
          title: l10n.memberIsRented,
          value: _form.isRenter,
          onChanged: (v) => setState(
            () => _form = _form.copyWith(isRenter: v ?? false),
          ),
        ),
        MemberToggleTile(
          title: l10n.memberSameAsPresent,
          value: _form.sameAsPresent,
          onChanged: (v) => setState(
            () => _form = _form.copyWith(sameAsPresent: v ?? false),
          ),
        ),
        if (!_form.sameAsPresent) ...[
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 20),
          MemberSubTitle(l10n.formPermanentAddress),
          MemberFieldGrid(
            children: [
              MemberReadOnlyValue(
                label: l10n.memberCountry,
                value: _form.locationAt(
                  MemberAddressSide.permanent,
                  MemberLocationLevel.country,
                )?.text ??
                    '—',
                icon: Icons.public,
              ),
              ..._cascade(MemberAddressSide.permanent),
            ],
          ),
        ],
      ],
    );
  }

  /// The five levels the officer picks, in cascade order. Country is excluded —
  /// see [MemberLocationLevel.isSelectable].
  List<Widget> _cascade(MemberAddressSide side) => [
        for (final level in MemberLocationLevel.values)
          if (level.isSelectable)
            MemberPickerInput(
              label: _locationLabel(level),
              value: _form.locationAt(side, level)?.text,
              required: !side.isPermanent,
              errorText: !side.isPermanent &&
                      _locationError &&
                      _form.firstMissingPresentLevel == level
                  ? l10n.memberLocationRequired
                  : null,
              onTap: () => _chooseLevel(side, level),
            ),
      ];

  Widget _imagesStep() => MemberPhotosSection(
        files: _form.files,
        onCapture: _capture,
        onPickFile: _pickFile,
        onClear: (field) => _setFile(field, null),
        nidScanStatus: _nidScanStatus,
        extractedFieldLabels: _ocrExtractedLabels,
        onRescanNid: () => unawaited(_runNidOcr(overwriteManual: true)),
      );

  Widget _otherStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MemberFieldGrid(
          children: [
            MemberPickerInput(
              label: l10n.memberAcademicQualification,
              value: _keptLabel(
                _form.academicQualification,
              )?.replaceAll('_', ' '),
              onTap: () => _chooseLookup(
                MemberLookup.academicQualification,
                l10n.memberAcademicQualification,
              ),
            ),
            MemberPickerInput(
              label: l10n.formOccupation,
              value: _keptLabel(_form.occupation),
              onTap: () =>
                  _chooseLookup(MemberLookup.occupation, l10n.formOccupation),
            ),
            _moneyField(l10n.memberAdmissionFee, MemberTextField.admissionFee,
                Icons.payments_outlined),
            _moneyField(l10n.memberPassbookFee, MemberTextField.passbookFee,
                Icons.account_balance_wallet_outlined),
            _moneyField(
              l10n.memberCompulsorySavingsTarget,
              MemberTextField.compulsorySavingsTarget,
              Icons.savings_outlined,
            ),
            _moneyField(
              l10n.memberVolunteerSavingsTarget,
              MemberTextField.volunteerSavingsTarget,
              Icons.volunteer_activism_outlined,
            ),
            _moneyField(
              l10n.memberInitialSavingsAmount,
              MemberTextField.initialSavingsAmount,
              Icons.account_balance_outlined,
              required: true,
            ),
            MemberTextInput(
              label: l10n.memberPassbookNo,
              controller: _ctrl(MemberTextField.passbookNo),
              icon: Icons.numbers,
              onChanged: (v) => _setText(MemberTextField.passbookNo, v),
            ),
            MemberTextInput(
              label: l10n.memberVerificationNote,
              controller: _ctrl(MemberTextField.verificationNote),
              icon: Icons.verified_outlined,
              onChanged: (v) => _setText(MemberTextField.verificationNote, v),
            ),
            MemberPickerInput(
              label: l10n.memberRemarks,
              value: (_keptLabel(_form.remarksOption) ?? _form.remarks)
                  ?.replaceAll('_', ' '),
              onTap: () => _chooseLookup(
                MemberLookup.remarks,
                l10n.memberRemarks,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        MemberFieldGrid(
          children: [
            MemberTextInput(
              label: l10n.memberIdentifierName,
              controller: _ctrl(MemberTextField.identifierName),
              icon: Icons.person_outline,
              onChanged: (v) => _setText(MemberTextField.identifierName, v),
            ),
            MemberTextInput(
              label: l10n.memberRelationWith,
              controller: _ctrl(MemberTextField.relationWith),
              icon: Icons.people_outline,
              onChanged: (v) => _setText(MemberTextField.relationWith, v),
            ),
            MemberPickerInput(
              label: l10n.memberReferenceMember,
              value: _keptLabel(_form.referenceMember),
              onTap: () => _chooseLookup(
                MemberLookup.referenceMember,
                l10n.memberReferenceMember,
              ),
            ),
            MemberTextInput(
              label: l10n.memberIncomeType,
              controller: _ctrl(MemberTextField.incomeType),
              icon: Icons.category_outlined,
              onChanged: (v) => _setText(MemberTextField.incomeType, v),
            ),
            _moneyField(
                l10n.memberIncomeAmount, MemberTextField.incomeAmount, Icons.attach_money),
            MemberTextInput(
              label: l10n.memberFamilyMember,
              controller: _ctrl(MemberTextField.familyMember),
              icon: Icons.family_restroom,
              keyboardType: TextInputType.number,
              formatters: [_digitsOnly],
              onChanged: (v) => _setText(MemberTextField.familyMember, v),
            ),
            MemberTextInput(
              label: l10n.memberChildren,
              controller: _ctrl(MemberTextField.children),
              icon: Icons.child_care,
              keyboardType: TextInputType.number,
              formatters: [_digitsOnly],
              onChanged: (v) => _setText(MemberTextField.children, v),
            ),
            _moneyField(l10n.memberTotalIncome, MemberTextField.totalIncome,
                Icons.account_balance_wallet_outlined),
            MemberTextInput(
              label: l10n.memberResidentialHouseArea,
              controller: _ctrl(MemberTextField.residentialHouseArea),
              icon: Icons.home_outlined,
              onChanged: (v) => _setText(MemberTextField.residentialHouseArea, v),
            ),
            MemberTextInput(
              label: l10n.memberLocation,
              controller: _ctrl(MemberTextField.location),
              icon: Icons.location_on_outlined,
              onChanged: (v) => _setText(MemberTextField.location, v),
            ),
            MemberTextInput(
              label: l10n.memberArableLandArea,
              controller: _ctrl(MemberTextField.arableLandArea),
              icon: Icons.landscape_outlined,
              onChanged: (v) => _setText(MemberTextField.arableLandArea, v),
            ),
          ],
        ),
        const SizedBox(height: 16),
        MemberToggleTile(
          title: l10n.memberPreviouslyLoanReceiver,
          value: _form.previouslyLoanReceiver,
          onChanged: (v) => setState(() => _form =
              _form.copyWith(previouslyLoanReceiver: v ?? false)),
        ),
        MemberToggleTile(
          title: l10n.memberRelatedToOtherProgram,
          value: _form.relatedToOtherProgram,
          onChanged: (v) => setState(
              () => _form = _form.copyWith(relatedToOtherProgram: v ?? false)),
        ),
        MemberToggleTile(
          title: l10n.memberMemberOfOtherOrganization,
          value: _form.memberOfOtherOrganization,
          onChanged: (v) => setState(() => _form =
              _form.copyWith(memberOfOtherOrganization: v ?? false)),
        ),
      ],
    );
  }

  // --- Field helpers -------------------------------------------------------

  /// A digit field whose count and hint both come from [MemberFormValidator], so
  /// the live counter, the length limiter and the save-time rule cannot disagree
  /// about how long a NID is.
  Widget _digitsField({
    required String label,
    required MemberTextField field,
    required MemberField rule,
    required IconData icon,
  }) {
    final digits = MemberFormValidator.requiredDigits(rule)!;
    return MemberDigitsInput(
      label: label,
      controller: _ctrl(field),
      digits: digits,
      icon: icon,
      emptyHint: _digitHint(rule),
      invalid: (text) => text.length != digits ? _digitHint(rule) : null,
      onChanged: (v) => _setText(field, v),
    );
  }

  Widget _phoneField({
    required String label,
    required MemberTextField field,
    required MemberField rule,
    required IconData icon,
    bool required = false,
  }) {
    final digits = MemberFormValidator.requiredDigits(rule)!;
    return MemberDigitsInput(
      label: label,
      controller: _ctrl(field),
      digits: digits,
      icon: icon,
      startsWith01: true,
      required: required,
      emptyHint: _phoneLengthHint(rule),
      invalid: (text) {
        if (text.length != digits) return _phoneLengthHint(rule);
        if (!text.startsWith(rulePhonePrefix)) return l10n.formContactStart01;
        return null;
      },
      onChanged: (v) => _setText(field, v),
    );
  }

  Widget _moneyField(
    String label,
    MemberTextField field,
    IconData icon, {
    bool required = false,
  }) {
    return MemberMoneyInput(
      label: label,
      controller: _ctrl(field),
      icon: icon,
      required: required,
      // Without this the amount is on screen but absent from the form, so the
      // officer sees a filled fee and sends an empty one.
      onChanged: (v) => _setText(field, v),
    );
  }

  /// Date of birth with its derived age, always side by side — the age is a
  /// consequence of the date, and putting them apart invites the officer to
  /// believe the age is an independent field they can type.
  Widget _dobAgeRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 6,
          child: MemberDateInput(
            label: l10n.formDateOfBirth,
            controller: _dateOfBirth,
            icon: Icons.cake_outlined,
            required: true,
            onTap: () => _pickDate(MemberDateField.dateOfBirth, isBirthDate: true),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 4,
          child: MemberTextInput(
            label: l10n.memberAge,
            controller: _age,
            icon: Icons.calendar_month_outlined,
            readOnly: true,
          ),
        ),
      ],
    );
  }

  List<MemberDropdownOption> get _maritalOptions =>
      _dropdowns['maritalStatus'] ?? const [];

  List<MemberDropdownOption> get _genderOptions =>
      _dropdowns['gender'] ?? const [];

  /// Marital status with the spouse name, always side by side. The spouse field
  /// stays disabled until the officer picks "Married", and is cleared when they
  /// pick anything else, so a stale name cannot be left on the payload.
  Widget _maritalRow() {
    final isMarried = _form.maritalStatus?.wireCode.toUpperCase() == 'M';
    final options = _maritalOptions;
    final currentValue = options
        .where((o) =>
            o == _form.maritalStatus ||
            o.wireCode.toUpperCase() ==
                _form.maritalStatus?.wireCode.toUpperCase())
        .firstOrNull;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: MemberSelectInput<MemberDropdownOption>(
            label: l10n.formMaritalStatus,
            value: currentValue,
            options: options,
            labelOf: _maritalLabel,
            icon: Icons.groups_outlined,
            required: true,
            onChanged: (value) => setState(() {
              _form = _form.copyWith(maritalStatus: value);
              if (value?.wireCode.toUpperCase() != 'M') {
                _ctrl(MemberTextField.spouseName).clear();
                _setText(MemberTextField.spouseName, '');
              }
            }),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: MemberTextInput(
            label: l10n.formSpouseName,
            controller: _ctrl(MemberTextField.spouseName),
            icon: Icons.person_outline,
            readOnly: !isMarried,
            onChanged: (v) => _setText(MemberTextField.spouseName, v),
          ),
        ),
      ],
    );
  }

  /// The API's letter travels with the value, so nothing here has to recover it
  /// from a displayed label — reordering an ARB entry cannot change what is
  /// sent to the server.
  String _maritalLabel(MemberDropdownOption status) =>
      switch (status.wireCode.toUpperCase()) {
        'M' => l10n.formMarried,
        'U' => l10n.formUnmarried,
        'W' => l10n.formWidowed,
        'D' => l10n.formDivorced,
        _ => status.text.isNotEmpty ? status.text : l10n.memberOther,
      };

  /// A lookup label, showing "kept — connect to change" for an id restored
  /// without its text (the lookups never loaded offline). Display only: the
  /// payload still sends the bare id.
  String? _keptLabel(MemberDropdownOption? option) => option == null
      ? null
      : (option.text.isNotEmpty ? option.text : l10n.memberLookupKept);

  String _genderLabel(MemberDropdownOption gender) =>
      switch (gender.wireCode.toUpperCase()) {
        'M' => l10n.proposalMale,
        'F' => l10n.proposalFemale,
        _ => gender.text.isNotEmpty ? gender.text : l10n.memberOther,
      };

  Future<void> _chooseLookup(MemberLookup lookup, String label) async {
    var items = _dropdowns[lookup.name] ?? const <MemberDropdownOption>[];
    if (lookup == MemberLookup.remarks && items.isEmpty) {
      items = _dropdowns['remarks'] ?? const <MemberDropdownOption>[];
    }
    if (lookup == MemberLookup.referenceMember) {
      var members = await _syncDao.allMembers();
      if (members.isEmpty) {
        await _lookups();
        members = await _syncDao.allMembers();
      }
      if (!mounted) return;
      items = members
          .map((m) => MemberDropdownOption(
                value: m.id,
                text: '${m.code} - ${m.name}',
              ))
          .toList();
    } else if (lookup == MemberLookup.authorizedPerson) {
      final officer = context.read<AuthCubit>().officer;
      if (officer != null) {
        final officerOption = MemberDropdownOption(
          value: officer.employeeId,
          text: officer.name,
        );
        if (items.isEmpty) {
          items = [officerOption];
        } else if (!items.any((o) => o.value == officer.employeeId)) {
          items = [officerOption, ...items];
        }
      }
    }
    if (items.isEmpty && lookup == MemberLookup.remarks) {
      final currentText = _form.remarks ?? '';
      final controller = TextEditingController(text: currentText);
      final custom = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(label),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(hintText: label),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.actionCancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: Text(l10n.actionSave),
            ),
          ],
        ),
      );
      if (custom != null && mounted) {
        final option = MemberDropdownOption(value: 0, text: custom);
        _setLookup(lookup, option);
        _ctrl(MemberTextField.remarks).text = custom;
        _setText(MemberTextField.remarks, custom);
      }
      return;
    }
    if (items.isEmpty) {
      _toast(l10n.memberLocationLoadFailed, context.semantics.danger);
      return;
    }
    final picked = await showSearchablePicker<MemberDropdownOption>(
      context: context,
      title: label,
      items: items,
      label: (option) => option.text.replaceAll('_', ' '),
      selected: _form.lookups[lookup],
    );
    if (picked != null) {
      _setLookup(lookup, picked);
      if (lookup == MemberLookup.remarks) {
        _ctrl(MemberTextField.remarks).text = picked.text;
        _setText(MemberTextField.remarks, picked.text);
      }
    }
  }

  /// Opens one level of the address cascade.
  ///
  /// Division is a static list from the dropdown payload; every level below it
  /// is fetched per parent and cached, so present and permanent districts tapped
  /// in quick succession share one request. A level that cannot load shows a
  /// toast rather than a dead picker, and the officer can carry on without it.
  Future<void> _chooseLevel(
    MemberAddressSide side,
    MemberLocationLevel level,
  ) async {
    final items = await _optionsFor(side, level);
    if (!mounted) return;

    if (items.isEmpty) {
      _toast(l10n.memberLocationLoadFailed, context.semantics.danger);
      return;
    }

    final picked = await showSearchablePicker<MemberDropdownOption>(
      context: context,
      title: _locationLabel(level),
      items: items,
      label: (option) => option.text,
      selected: _form.locationAt(side, level),
    );
    if (picked != null) _setLocation(side, level, picked);
  }

  Future<List<MemberDropdownOption>> _optionsFor(
    MemberAddressSide side,
    MemberLocationLevel level,
  ) async {
    if (level.isStatic) return _dropdowns[level.wireName] ?? const [];

    final parent = _form.locationAt(side, level.parent!);
    if (parent == null) return const [];
    return _lookups.childrenOf(parent.value);
  }
}
