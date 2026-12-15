import 'dart:io';

import 'package:coast_mfi/core/network/trusted_certificates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('getCoastSecurityContext returns an isolated SecurityContext without throwing', () {
    final context1 = getCoastSecurityContext();
    final context2 = getCoastSecurityContext();

    expect(context1, isA<SecurityContext>());
    expect(identical(context1, context2), isTrue);
  });
}
