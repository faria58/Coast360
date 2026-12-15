import 'package:drift/drift.dart';

/// What kind of work is queued.
///
/// All three are blocked on the vendor: `/collection/*` returns 404, and member
/// entry and loan proposal have no endpoints at all. The queue is therefore the
/// system of record until real routes exist, and must not lose anything.
enum OutboxType { collection, memberEntry, loanProposal }

enum OutboxStatus {
  /// Saved locally, waiting for a connection.
  pending,

  /// Handed to the server; the outcome is not yet known.
  ///
  /// An entry killed in this state is the dangerous case — it may or may not
  /// have been applied. It is recovered on startup by being returned to
  /// [pending] and retried under its existing `idempotencyKey`.
  inFlight,

  /// Accepted by the server.
  synced,

  /// Rejected for a reason retrying will not fix. Stays visible in the sync
  /// centre so an officer can tell a supervisor exactly what did not go.
  failed,
}

/// The durable queue of everything recorded offline.
///
/// This table is the reason saving a collection can never fail for connectivity
/// reasons: the officer's action commits here, locally, and the network is
/// somebody else's problem afterwards.
@DataClassName('OutboxRow')
class OutboxEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get type => textEnum<OutboxType>()();
  TextColumn get status =>
      textEnum<OutboxStatus>().withDefault(const Constant('pending'))();

  /// The exact request body, built at save time.
  ///
  /// Serialised up front rather than rebuilt at upload time so that a payload
  /// always reflects the data as it was when the officer recorded it — a later
  /// sync must not silently pick up a changed due amount.
  TextColumn get payloadJson => text()();

  /// Stable per entry and preserved across retries, so a request that timed out
  /// after the server committed it cannot be applied twice.
  ///
  /// The API has no documented idempotency support, so this is currently
  /// client-side bookkeeping — raise it with the vendor alongside the missing
  /// upload route.
  TextColumn get idempotencyKey => text().unique()();

  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  /// The working date the officer had set — not the device clock at save time.
  DateTimeColumn get workingDate => dateTime()();
}

/// The locally recorded collection, kept separately from its outbox entry.
///
/// Two tables rather than one because they answer different questions:
/// [OutboxEntries] is transport state ("has this reached the server?"), while
/// this is the domain record that the daily sheet reads to show what has been
/// collected today. Keeping them apart means the queue can eventually be pruned
/// without erasing the officer's record of the day.
@DataClassName('CollectionRow')
class CollectionRecords extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Null only if the outbox row were ever deleted; normally set.
  IntColumn get outboxId => integer().nullable()();

  IntColumn get memberId => integer()();
  IntColumn get groupId => integer()();
  IntColumn get registerId => integer()();

  /// Stamped from the officer's profile, since the upload payload requires it.
  IntColumn get officeId => integer()();

  DateTimeColumn get workingDate => dateTime()();

  RealColumn get compulsorySaving => real().withDefault(const Constant(0))();
  RealColumn get voluntarySaving => real().withDefault(const Constant(0))();
  RealColumn get loanAmount => real().withDefault(const Constant(0))();
  RealColumn get termSavingAmount => real().withDefault(const Constant(0))();

  /// Money handed back to the member out of what was collected.
  ///
  /// A refund is money taken in this visit and given straight back, so it pulls
  /// both ways: it is part of [totalAmount] (the officer physically has the
  /// difference) and it is what the daily sheet's "cash out" figure adds up. A
  /// member's refund cannot exceed min(1,000, their available balance) — that
  /// limit is a client rule, enforced at save, not a database constraint.
  RealColumn get compulsorySavingRefund => real().withDefault(const Constant(0))();
  RealColumn get voluntarySavingRefund => real().withDefault(const Constant(0))();

  /// Sum of the parts, stored rather than recomputed so the daily sheet can
  /// total a group without unpacking every payload.
  RealColumn get totalAmount => real()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  List<String> get customConstraints => [
    // One collection per member per working date. Prevents a double-tap or
    // a re-entered member from silently creating two cash records for the
    // same visit.
    'UNIQUE (member_id, working_date)',
  ];
}
