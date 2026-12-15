import 'package:drift/drift.dart';

/// Tables mirroring `BulkProcess/Export`.
///
/// Column names and nullability were taken from a real export captured on
/// 07 Sep 2026 (`test/fixtures/export_register_1.json`), not from the written
/// spec — several fields the spec implies are populated are in fact almost
/// always null, and the schema reflects what the server actually sends.
///
/// Amounts are stored as REAL because that is what the API sends
/// (e.g. `6694.87`). Values here are at most ~110,000, far inside the range
/// where a double represents 2-decimal money exactly, so this round-trips the
/// server's own figures without introducing a conversion of our own.

@DataClassName('RegisterRow')
class Registers extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();

  /// When this register last completed a full pull. Null means never synced.
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  /// The server's own `transactionDate` for the export.
  DateTimeColumn get transactionDate => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('GroupRow')
class Groups extends Table {
  IntColumn get id => integer()();

  /// Which register this group came from. Groups are scoped to a register, so
  /// this is how a pull knows what to replace.
  IntColumn get registerId => integer()();
  TextColumn get name => text()();

  /// Null for 69 of 70 groups in the live data — the map feature has no data
  /// behind it yet.
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MemberRow')
class Members extends Table {
  IntColumn get id => integer()();
  IntColumn get groupId => integer()();

  /// Denormalised from the group so the collection sheet and the search index
  /// can filter by register without a join.
  IntColumn get registerId => integer()();

  TextColumn get code => text()();
  TextColumn get name => text()();
  TextColumn get contactNo => text().nullable()();
  TextColumn get presentAddress => text().nullable()();

  /// Null for every member in the live export.
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  IntColumn get showingComponentId => integer().nullable()();

  // --- generalSaving, folded in ------------------------------------------
  // A 1:1 object in the payload, so it lives here rather than in its own table.
  // Nullable because one member in the sample has no generalSaving at all.
  IntColumn get compulsorySummaryId => integer().nullable()();
  RealColumn get compulsoryAmount => real().nullable()();
  IntColumn get voluntarySummaryId => integer().nullable()();
  RealColumn get voluntaryAmount => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MemberLoanRow')
class MemberLoans extends Table {
  /// `summaryId` is unique across members in the live data, so it serves as the
  /// primary key directly. It is also the id the upload payload references.
  IntColumn get summaryId => integer()();
  IntColumn get memberId => integer()();
  IntColumn get loanComponentId => integer()();

  /// Pre-formatted display label, e.g. `G - 282.1 - Agrosor-TI46I7D`.
  TextColumn get component => text()();

  /// The amount owed this cycle. **Always present** in the live data, which is
  /// why the collection sheet pre-fills from this rather than from [target].
  ///
  /// Can be negative: one loan in the sample sits at -2000, meaning the member
  /// has overpaid and holds a credit. The entry UI must not offer to "collect"
  /// a negative amount.
  RealColumn get due => real()();

  /// Null for 95% of loans in the live data — not usable as a primary figure.
  RealColumn get target => real().nullable()();

  /// Null for 82% of loans.
  RealColumn get realizableAmount => real().nullable()();

  @override
  Set<Column> get primaryKey => {summaryId};
}

/// DPS/FDR holdings.
///
/// `termSavings[]` is empty for **every** member in every register, so the real
/// shape has never been observed. Rather than invent columns that would need a
/// migration once real data appears, the raw JSON is stored verbatim and can be
/// parsed properly when the vendor's data starts populating it.
@DataClassName('TermSavingRow')
class TermSavings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get memberId => integer()();
  TextColumn get rawJson => text()();
}

/// Historical transaction rows shown on a member's profile.
///
/// The largest table by far — 20,383 rows across all registers.
@DataClassName('MemberReportRow')
class MemberReports extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get memberId => integer()();

  DateTimeColumn get date => dateTime().nullable()();
  RealColumn get receipt => real().nullable()();
  RealColumn get payment => real().nullable()();
  TextColumn get loanNo => text().nullable()();
  DateTimeColumn get disburseDate => dateTime().nullable()();
  RealColumn get disbursePrinciple => real().nullable()();
  RealColumn get disburseServiceCharge => real().nullable()();
  RealColumn get principalRepayment => real().nullable()();
  RealColumn get serviceChargeRepayment => real().nullable()();
  RealColumn get installment => real().nullable()();
  RealColumn get principalAmount => real().nullable()();
  RealColumn get serviceCharge => real().nullable()();
}

/// Loan products. Shared across registers, so keyed on the server's id alone.
@DataClassName('LoanComponentRow')
class LoanComponents extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();

  /// Observed values: W (weekly), M (monthly), B, S.
  TextColumn get paymentFrequency => text().nullable()();

  /// The proposal amount band enforced by the loan-proposal form. Both are
  /// always present in the live data.
  RealColumn get minimumLimit => real().nullable()();
  RealColumn get maximumLimit => real().nullable()();

  /// Observed values: G (group), P (personal).
  TextColumn get loanType => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LoanPurposeRow')
class LoanPurposes extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Local cache for member dropdown lookups and geo location options.
@DataClassName('MemberLookupRow')
class MemberLookups extends Table {
  TextColumn get key => text()();
  TextColumn get dataJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}
