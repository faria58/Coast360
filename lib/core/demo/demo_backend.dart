import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import '../utils/app_date.dart';

/// One canned answer: an HTTP status and a decoded JSON body.
class DemoReply {
  const DemoReply(this.status, this.body);

  final int status;
  final Object? body;
}

/// A stand-in for COAST's API, answering on the device in demo mode.
///
/// Replies have the server's real shapes — the same envelope, the same quirks
/// (a wrong password is a 404, an unknown register is a 200 with empty arrays,
/// a CDO's register list is `null`) — so the app's own parsing and error
/// handling run exactly as they do against the live host.
///
/// Data comes from `assets/demo/demo_data.json.gz`, built by
/// `tool/build_demo_data.py` from the real 07 Sep 2026 capture with identities
/// replaced and DPS / target / rebate figures added.
///
/// Scenarios, chosen at sign-in:
/// * any user id and password — a Branch Accountant whose registers list
/// * user id `7700` or `6613` — a Credit and Development Officer, whose
///   registers come back `null` (the live vendor blocker)
/// * password `wrong` — the server's "Wrong password." (HTTP 404)
/// * a member named with "duplicate" — the duplicate check refuses it
class DemoBackend {
  DemoBackend({
    Future<Map<String, dynamic>> Function()? loadData,
    this.latency = const Duration(milliseconds: 350),
  }) : _loadData = loadData ?? _loadBundledData;

  /// The one used by the app's HTTP clients.
  static final DemoBackend instance = DemoBackend();

  static const String assetPath = 'assets/demo/demo_data.json.gz';

  /// User ids that sign in as a Credit and Development Officer. The login
  /// field takes digits only, so these are the two real CDO accounts' ids
  /// (`cdo` is kept for tests and tools that call the backend directly).
  static const Set<String> cdoUserIds = {'7700', '6613', 'cdo'};

  final Future<Map<String, dynamic>> Function() _loadData;

  /// A pause before each reply, so loading states are visible by hand.
  final Duration latency;

  Future<Map<String, dynamic>>? _data;
  bool _signedInAsCdo = false;
  int _tokenSerial = 0;
  int _createdMembers = 0;

  Future<Map<String, dynamic>> get _store => _data ??= _loadData();

  static Future<Map<String, dynamic>> _loadBundledData() async {
    final bytes = await rootBundle.load(assetPath);
    final raw = GZipCodec().decode(bytes.buffer.asUint8List());
    return jsonDecode(utf8.decode(raw)) as Map<String, dynamic>;
  }

  /// Answers one request. Anything not recognised is a 404 with an empty
  /// body — the same as the real server's missing route — and is never passed
  /// on to the network.
  Future<DemoReply> handle(RequestOptions options) async {
    final route = _route(options.uri);
    final isRegisterExport =
        route == 'bulkprocess/export' &&
        options.uri.queryParameters.containsKey('registerId');
    // The full register is ~1 MB on the wire; let it look like a download.
    await Future<void>.delayed(isRegisterExport ? latency * 3 : latency);

    return switch ((options.method.toUpperCase(), route)) {
      // New sign-in route; `account/login` kept for the demo's older callers.
      ('POST', 'auth/signin') => _login(options.data),
      ('POST', 'account/login') => _login(options.data),
      ('POST', 'account/refreshtokenwithmodulemenu') => _moduleToken(),
      ('GET', 'bulkprocess/export') => await _export(options.uri),
      ('GET', 'member/getalldropdowndata') => await _dropdowns(),
      ('GET', 'mfglobaldropdown/getgeolocationbyparentid') => _geoChildren(
        options.uri,
      ),
      ('POST', 'member/checker') => _memberChecker(options.data),
      ('POST', 'member/create') => _memberCreate(options.data),
      // The member API on the data port (dev_nuha's contract).
      ('POST', 'member/add') => _memberCreate(options.data),
      ('POST', 'collection/bulk') => _collections(options.data),
      ('POST', 'collection/single') => _collections([options.data]),
      _ => const DemoReply(404, ''),
    };
  }

  /// `api/v1/account/login` → `account/login`, lower-cased: the server's
  /// routes are case-insensitive (`member/Create`).
  static String _route(Uri uri) {
    final path = uri.path.toLowerCase();
    const prefix = '/api/v1/';
    final at = path.indexOf(prefix);
    return at < 0 ? path : path.substring(at + prefix.length);
  }

  static Map<String, dynamic> _envelope(
    Object? data, {
    int status = 200,
    String message = '',
  }) => {'statusCode': status, 'message': message, 'data': data};

  // --- Authentication ------------------------------------------------------

  DemoReply _login(Object? body) {
    final fields = body is Map ? body : const {};
    final userId = (fields['username'] ?? fields['userId'] ?? '')
        .toString()
        .trim();
    final password = (fields['password'] ?? '').toString();

    if (password == 'wrong') {
      return DemoReply(
        404,
        _envelope(null, status: 404, message: 'Wrong password.'),
      );
    }

    _signedInAsCdo = cdoUserIds.contains(userId.toLowerCase());
    _tokenSerial++;
    return DemoReply(
      200,
      _envelope({
        'refreshToken': 'demo-login-token-$_tokenSerial',
        'authToken': 'demo-auth-token-$_tokenSerial',
        'notification': {'count': 0, 'summary': null},
        'modules': [_microFinanceModule()],
        'personal': {
          'userId': userId.isEmpty ? 'demo' : userId,
          'employeeId': 9001,
          'office_type_id': 4,
          'office_type': 'Branch',
          'emp_code': 'DEMO-9001',
          'emp_name': _signedInAsCdo ? 'Demo Field Officer' : 'Demo Accountant',
          'office_id': 93,
          'office_name': '204420 - Demo Branch',
          'email': '',
          'department': 'Micro Finance',
          'designation': _signedInAsCdo
              ? 'Credit and Development Officer'
              : 'Branch Accountant',
          'image_url': '',
        },
        'isPrivilegedUser': false,
      }),
    );
  }

  Map<String, dynamic> _microFinanceModule() => {
    'module_id': 4,
    'role_id': _signedInAsCdo ? '24' : '27',
    'role_short_code': null,
    'module_name': 'Micro Finance',
    'secend_div_class': '',
    'icon_class': '',
    'title': 'Micro Finance',
    'url': '',
    'display_order': 1,
  };

  DemoReply _moduleToken() {
    _tokenSerial++;
    return DemoReply(
      200,
      _envelope({
        'accessToken': null,
        'refreshToken': 'demo-module-token-$_tokenSerial',
        'authToken': null,
        // The live server reports its own system date; here it is today, so
        // the working date the app adopts is the real calendar date.
        'transactionDate': AppDate.member(DateTime.now()),
        'personal': null,
        'modules': [_microFinanceModule()],
        'menus': const [],
        'notification': {'count': 0, 'summary': null},
      }),
    );
  }

  // --- Offline export ------------------------------------------------------

  Future<DemoReply> _export(Uri uri) async {
    final store = await _store;
    final requested = uri.queryParameters['registerId'];

    if (requested == null) {
      // Discovery. A managerial account gets only the register list. A CDO gets
      // no registers but every group and member in the same response — the live
      // server's behaviour — which is what drives the field-account view.
      final fields = <String, dynamic>{
        'transactionDate': null,
        'components': null,
        'purposes': null,
        'groups': null,
        'members': null,
        'registers': store['registers'],
      };
      if (_signedInAsCdo) {
        final register = (store['exports'] as Map<String, dynamic>)['1']
            as Map<String, dynamic>;
        fields['registers'] = null;
        fields['groups'] = register['groups'];
        fields['members'] = register['members'];
      }
      return DemoReply(200, _envelope(fields));
    }

    final exports = store['exports'] as Map<String, dynamic>;
    final export = exports[requested];
    if (export != null) {
      // The register download also carries the member form's lookups and the
      // location tree, which LookupDao caches for offline member entry.
      return DemoReply(
        200,
        _envelope({...(export as Map<String, dynamic>), ..._exportLookups()}),
      );
    }

    // An unknown or empty register: 200 with empty collections — the live
    // server cannot be told apart from an empty branch either.
    return DemoReply(
      200,
      _envelope({
        'transactionDate': null,
        'components': const [],
        'purposes': const [],
        'groups': const [],
        'members': const [],
        'registers': null,
      }),
    );
  }

  /// The lookup lists and location tree the register download carries.
  ///
  /// Locations are a small synthetic tree: 8 divisions, then three children
  /// per parent for district, upazila, union and village — enough for every
  /// level of the member form's cascade to have something to pick.
  static Map<String, dynamic> _exportLookups() {
    List<Map<String, dynamic>> options(List<String> names) => [
      for (var i = 0; i < names.length; i++)
        {'value': i + 1, 'text': names[i], 'selected': false},
    ];

    const divisions = [
      'Barishal',
      'Chattogram',
      'Dhaka',
      'Khulna',
      'Mymensingh',
      'Rajshahi',
      'Rangpur',
      'Sylhet',
    ];
    const levels = ['District', 'Upazila', 'Union', 'Village'];
    final geo = <Map<String, dynamic>>[];
    var parents = <int>[];
    for (var i = 0; i < divisions.length; i++) {
      final id = i + 1;
      geo.add(_geo(id, 1, divisions[i], null));
      parents.add(id);
    }
    for (var level = 0; level < levels.length; level++) {
      final next = <int>[];
      for (final parent in parents) {
        for (var c = 1; c <= 3; c++) {
          final id = parent * 10 + c;
          geo.add(_geo(id, level + 2, '${levels[level]} $id', parent));
          next.add(id);
        }
      }
      parents = next;
    }

    return {
      'occupation': options([
        'Agriculture',
        'Small business',
        'Fishing',
        'Livestock',
        'Day labour',
        'Tailoring',
        'Housewife',
        'Other',
      ]),
      'academicQualification': options([
        'Illiterate',
        'Can sign',
        'Primary',
        'SSC',
        'HSC',
        'Graduate',
      ]),
      'remarks': options(['New member', 'Re-admission', 'Transferred in']),
      'maritalStatus': options(['Married', 'Unmarried', 'Widowed', 'Divorced']),
      'gender': options(['Male', 'Female', 'Other']),
      'geolocations': geo,
    };
  }

  static Map<String, dynamic> _geo(
    int id,
    int type,
    String name,
    int? parent,
  ) => {
    'geoLocationId': id,
    'geoLocationType': type,
    'geoLocationCode': '$id',
    'geoLocationName': name,
    'parentId': parent,
    'isActive': true,
  };

  // --- Member entry --------------------------------------------------------

  Future<DemoReply> _dropdowns() async {
    final store = await _store;
    final register =
        (store['exports'] as Map<String, dynamic>)['1'] as Map<String, dynamic>;
    final groups = (register['groups'] as List).cast<Map<String, dynamic>>();
    final members = (register['members'] as List).cast<Map<String, dynamic>>();

    List<Map<String, dynamic>> options(List<String> names, {int start = 1}) => [
      for (var i = 0; i < names.length; i++)
        {'value': start + i, 'text': names[i], 'selected': false},
    ];

    return DemoReply(
      200,
      _envelope({
        'group': [
          for (final g in groups)
            {'value': g['groupId'], 'text': g['groupName'], 'selected': false},
        ],
        'occupation': options([
          'Agriculture',
          'Small business',
          'Fishing',
          'Livestock',
          'Day labour',
          'Tailoring',
          'Housewife',
          'Other',
        ]),
        'academicQualification': options([
          'Illiterate',
          'Can sign',
          'Primary',
          'SSC',
          'HSC',
          'Graduate',
        ]),
        'authorizedPerson': [
          {'value': 9001, 'text': 'Demo Accountant', 'selected': true},
          {'value': 9002, 'text': 'Demo Field Officer', 'selected': false},
        ],
        'remarks': options(['New member', 'Re-admission', 'Transferred in']),
        'referenceMember': [
          for (final m in members.take(25))
            {
              'value': m['memberId'],
              'text': '${m['memberCode']} - ${m['memberName']}',
              'selected': false,
            },
        ],
        'country': [
          {'value': 1, 'text': 'Bangladesh', 'selected': true},
        ],
        'division': options([
          'Barishal',
          'Chattogram',
          'Dhaka',
          'Khulna',
          'Mymensingh',
          'Rajshahi',
          'Rangpur',
          'Sylhet',
        ]),
        'admissionFee': 20,
        'passbookFee': 10,
        'securitySavingTarget': 50,
        'volunteerSavingTarget': 0,
        'presentCountryId': 1,
      }),
    );
  }

  /// One level down the location tree: three children per parent, ids derived
  /// from the parent so every level of the cascade has something to pick.
  DemoReply _geoChildren(Uri uri) {
    final parent = int.tryParse(uri.queryParameters['parentId'] ?? '') ?? 0;
    return DemoReply(
      200,
      _envelope([
        for (var i = 1; i <= 3; i++)
          {
            'value': parent * 10 + i,
            'text': 'Area ${parent * 10 + i}',
            'selected': false,
          },
      ]),
    );
  }

  static String _formField(Object? body, String name) {
    final lowerName = name.toLowerCase();
    if (body is FormData) {
      for (final field in body.fields) {
        if (field.key.toLowerCase() == lowerName) return field.value;
      }
    }
    if (body is Map) {
      for (final entry in body.entries) {
        if (entry.key.toString().toLowerCase() == lowerName) {
          return (entry.value ?? '').toString();
        }
      }
    }
    return '';
  }

  DemoReply _memberChecker(Object? body) {
    final name = _formField(body, 'MemberName');
    if (name.toLowerCase().contains('duplicate')) {
      return DemoReply(
        200,
        _envelope(
          null,
          status: 400,
          message: 'A member with these details already exists. (demo)',
        ),
      );
    }
    return DemoReply(200, _envelope(true));
  }

  DemoReply _memberCreate(Object? body) {
    _createdMembers++;
    return DemoReply(
      200,
      _envelope({
        'memberId': 700000 + _createdMembers,
        'memberName': _formField(body, 'MemberName'),
      }, message: 'Member created. (demo)'),
    );
  }

  // --- Collection upload ---------------------------------------------------

  /// The real response is per member: `[{memberId, Message, statuscode}]`.
  DemoReply _collections(Object? body) {
    final items = body is List ? body : const [];
    return DemoReply(
      200,
      _envelope([
        for (final item in items)
          {
            'memberId': item is Map ? item['memberId'] : null,
            'Message': 'Saved. (demo)',
            'statuscode': 200,
          },
      ]),
    );
  }
}
