import 'package:equatable/equatable.dart';

import 'module_access.dart';

/// The signed-in field officer, as the rest of the app needs them.
///
/// Deliberately smaller than the login payload: the app cares who this is and
/// which office they collect for, because `officeId` is stamped onto every
/// uploaded collection.
class Officer extends Equatable {
  const Officer({
    required this.userId,
    required this.employeeId,
    required this.name,
    required this.officeId,
    required this.officeName,
    this.designation,
    this.department,
    this.email,
    this.imageUrl,
    this.isPrivileged = false,
    this.modules = const [],
  });

  final int userId;
  final int employeeId;
  final String name;
  final int officeId;
  final String officeName;
  final String? designation;
  final String? department;
  final String? email;
  final String? imageUrl;
  final bool isPrivileged;

  /// Modules from the login response, persisted so the dashboard renders
  /// correctly on a cold start with no network — which is the normal way a
  /// field officer opens the app.
  final List<OfficerModule> modules;

  ModuleAccess get access => ModuleAccess(modules);

  @override
  List<Object?> get props => [userId, employeeId, officeId, modules];

  @override
  bool? get stringify => true;
}
