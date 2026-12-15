import 'package:equatable/equatable.dart';

/// Editable member-form fields extracted from a Bangladesh NID card via OCR.
///
/// Every property is nullable because OCR may only recover a subset of fields
/// from a single side or a noisy photo.
class NidOcrData extends Equatable {
  const NidOcrData({
    this.memberName,
    this.fatherName,
    this.motherName,
    this.dateOfBirth,
    this.nationalId,
    this.smartCard,
    this.genderCode,
  });

  static const NidOcrData empty = NidOcrData();

  final String? memberName;
  final String? fatherName;
  final String? motherName;
  final DateTime? dateOfBirth;

  /// 17-digit (or 13-digit old format when birth year is absent) NID number.
  final String? nationalId;

  /// 10-digit Smart NID card number.
  final String? smartCard;

  /// Single-letter gender wire code (`M` or `F`) when present in MRZ.
  final String? genderCode;

  bool get hasAnyField =>
      memberName != null ||
      fatherName != null ||
      motherName != null ||
      dateOfBirth != null ||
      nationalId != null ||
      smartCard != null ||
      genderCode != null;

  @override
  List<Object?> get props => [
        memberName,
        fatherName,
        motherName,
        dateOfBirth,
        nationalId,
        smartCard,
        genderCode,
      ];
}
