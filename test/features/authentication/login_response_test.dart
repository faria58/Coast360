import 'dart:convert';
import 'dart:io';

import 'package:coast_mfi/core/network/api_envelope.dart';
import 'package:coast_mfi/features/authentication/data/models/login_response_model.dart';
import 'package:flutter_test/flutter_test.dart';

/// Parses the real `account/login` response, first captured on 07 Sep 2026 and
/// recaptured on 04 Oct 2026 when the server renamed `token` to `refreshToken`.
///
/// This exists because of a live failure: the first build could not sign in at
/// all. `personal.userId` and `modules[].role_id` arrive as quoted strings
/// while the integers beside them do not, so a direct `as int?` cast threw
/// inside the envelope decode and surfaced as "could not read the server
/// response" — with no route past the login screen.
///
/// The fixture's JWTs are redacted; nothing here depends on their value.
void main() {
  late LoginResponseModel login;

  setUpAll(() {
    final json =
        jsonDecode(File('test/fixtures/login_response.json').readAsStringSync())
            as Map<String, dynamic>;

    final envelope = ApiEnvelope.fromJson<LoginResponseModel>(
      json,
      (data) => LoginResponseModel.fromJson(data as Map<String, dynamic>),
    );

    expect(envelope.isSuccess, isTrue);
    login = envelope.data!;
  });

  group('mixed numeric types in one payload', () {
    test('reads userId even though it is sent as a string', () {
      expect(login.personal!.userId, 4899);
    });

    test('reads employeeId, sent as a bare number', () {
      expect(login.personal!.employeeId, 605);
    });

    test('reads role_id, sent as a string, alongside a numeric module_id', () {
      final module = login.modules.first;
      expect(module.roleIds, [18]);
      expect(module.moduleId, 1);
    });

    test('role_id can hold several ids in one string', () {
      // The Accounts module comes back as "22,31". Parsing role_id as a single
      // integer yields nothing for this row, so the officer's roles on that
      // module disappear with no error anywhere.
      final accounts = login.modules.firstWhere(
        (m) => m.moduleName == 'Accounts',
      );
      expect(accounts.roleIds, [22, 31]);
    });

    test('every module resolves at least one role id', () {
      expect(login.modules.every((m) => m.roleIds.isNotEmpty), isTrue);
    });
  });

  group('officer profile', () {
    test('carries the identity the dashboard shows', () {
      final personal = login.personal!;
      expect(personal.empName, 'Omer Faruk ');
      expect(personal.designation, 'Branch Accountant');
      expect(personal.department, 'Micro Finance Program');
      expect(personal.email, 'sonarpara@coastbd.net');
    });

    test('carries the office stamped onto every uploaded collection', () {
      expect(login.personal!.officeId, 93);
      expect(login.personal!.officeName, '204420 - Sonarpara');
      expect(login.personal!.officeType, 'Branch');
    });
  });

  group('modules', () {
    test('returns the accessible module list', () {
      expect(login.modules, hasLength(5));
      expect(login.modules.first.moduleName, 'Administration');
    });

    test('carries no action-level permissions', () {
      // Milestone 3's Checker → Approval → Disburse screens need Add/Edit/View
      // granularity. Nothing in the response provides it — only a role_id per
      // module — so this is a standing blocker, asserted so it is noticed if
      // the vendor ever starts sending more.
      expect(login.modules.every((m) => m.roleShortCode == null), isTrue);
    });
  });

  test('both JWTs are present and distinct fields', () {
    // The vendor has not confirmed which is canonical; the app sends `refreshToken`.
    expect(login.refreshToken, isNotEmpty);
    expect(login.authToken, isNotEmpty);
  });

  // dev_nuha renamed the model field to `refreshToken`, matching the server's
  // key since 04 Oct 2026. The pre-October `token` key is no longer read.
  test('reads the session token from refreshToken', () {
    expect(login.refreshToken, '<redacted-jwt>');
  });

  test('isPrivilegedUser decodes as a bool', () {
    expect(login.isPrivilegedUser, isFalse);
  });
}
