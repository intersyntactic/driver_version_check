import 'dart:convert';
import 'dart:typed_data';

import 'package:is_driver_version_check/is_driver_version_check.dart';
import 'package:is_logbook_vocabulary/is_logbook_vocabulary.dart';
import 'package:test/test.dart';

void main() {
  final driver = DriverName.parse('web-request')!;
  Uint8List bytes(String s) => Uint8List.fromList(utf8.encode(s));

  group('DriverVersionExpectedBody', () {
    final id = '${'a' * 40}-${'b' * 12}';
    final version = DriverVersion.parseExpected(id)!;

    test('is exactly the driver and version lines, read back', () {
      final body = DriverVersionExpectedBody(driver, version).encode();
      expect(utf8.decode(body), 'driver web-request\nversion $id\n');
      final read = DriverVersionExpectedBody.parse(body)!;
      expect(read, DriverVersionExpectedBody(driver, version));
      expect(
        read.hashCode,
        DriverVersionExpectedBody(driver, version).hashCode,
      );
      expect(read.version.unit, isNull);
    });

    test('never writes a unit, even for a version read from a cgroup', () {
      final observed = DriverVersion.parse(
        '0::/system.slice/system-version_${'a' * 40}_${'b' * 12}.slice/'
        'intersyntactic-web-request-driver.service',
      )!;
      expect(observed.unit, isNotNull);
      final body = DriverVersionExpectedBody(driver, observed);
      expect(body.version.unit, isNull);
      expect(utf8.decode(body.encode()), 'driver web-request\nversion $id\n');
      expect(DriverVersionExpectedBody.parse(body.encode()), body);
    });

    test('refuses extra lines, a bad version and a bad driver', () {
      for (final bad in [
        'driver web-request\nversion $id\nmore\n',
        'driver web-request\nversion ${'a' * 40}\n',
        'driver a b\nversion $id\n',
        'version $id\ndriver web-request\n',
        'driver web-request\nversion $id',
        'zzzzzzzweb-request\nversion $id\n',
        'driver web-request\nzzzzzzzz$id\n',
        'driver wéb-request\nversion $id\n',
        'driver web-request\nrelease $id\n',
        'pool web-request\nversion $id\n',
      ]) {
        expect(
          DriverVersionExpectedBody.parse(bytes(bad)),
          isNull,
          reason: bad,
        );
      }
    });
  });
}
