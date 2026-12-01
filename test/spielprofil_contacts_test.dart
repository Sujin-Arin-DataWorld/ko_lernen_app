import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import 'package:ko_lernen_app/services/spielprofil_contacts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'local and international formats yield the identical server lookup value',
    () {
      const number = '+4930123456';
      final expected = sha256
          .convert(utf8.encode('hangul-sori/spielprofil/phone/v1:$number'))
          .toString();
      for (final local in ['030 123456', '+49 30 123456', '0049 30 123456']) {
        expect(SpielprofilContacts.lookupDigest(local, IsoCode.DE), expected);
      }
      expect(
        SpielprofilContacts.lookupDigest('not a number', IsoCode.DE),
        isNull,
      );
      expect(SpielprofilContacts.lookupDigest('123', IsoCode.DE), isNull);
    },
  );

  test('without an authenticated owner, requesting, skipping or finishing reads no contacts', () async {
    final service = SpielprofilContacts();
    expect(await service.requestSync(), isFalse);
    await service.finish();
    service.clear();
    expect(SpielprofilContacts.matchedNames, isEmpty);
    expect(await SpielprofilContacts.visibility(), isFalse);
  });
}
