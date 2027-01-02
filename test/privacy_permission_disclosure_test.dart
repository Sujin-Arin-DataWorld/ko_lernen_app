import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Keeps requested permissions and the privacy disclosures in step. A store
/// review rejects an app whose policy denies a permission it requests.
void main() {
  final androidManifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();
  final iosInfo = File('ios/Runner/Info.plist').readAsStringSync();
  final iosPrivacy = File('ios/Runner/PrivacyInfo.xcprivacy')
      .readAsStringSync();
  final detailedPolicy = File('docs/privacy.html').readAsStringSync();
  final livePolicy = File('hangul-sori-site-local/app/privacy/page.tsx')
      .readAsStringSync();
  final worksheet = File('docs/store/data-safety.md').readAsStringSync();

  test('contacts access is disclosed in every policy language', () {
    expect(androidManifest, contains('android.permission.READ_CONTACTS'));
    expect(iosInfo, contains('NSContactsUsageDescription'));
    for (final phrase in const [
      'Phone number and contacts',
      'Telefonnummer und Kontakte',
      '전화번호와 연락처',
    ]) {
      expect(detailedPolicy, contains(phrase));
    }
    for (final phrase in const ['Contacts:', 'Kontakte:', '연락처:']) {
      expect(livePolicy, contains('<b>$phrase</b>'));
    }
    for (final denial in const [
      'does not request location or contacts',
      'weder Standort noch Kontakte',
      '위치나 연락처 권한은 요청하지 않습니다',
    ]) {
      expect(detailedPolicy, isNot(contains(denial)));
    }
    expect(iosPrivacy, contains('NSPrivacyCollectedDataTypeContacts'));
    expect(iosPrivacy, contains('NSPrivacyCollectedDataTypePhoneNumber'));
  });

  test('microphone access is disclosed in every policy language', () {
    expect(androidManifest, contains('android.permission.RECORD_AUDIO'));
    expect(iosInfo, contains('NSMicrophoneUsageDescription'));
    for (final phrase in const ['Microphone:', 'Mikrofon:', '마이크:']) {
      expect(livePolicy, contains('<b>$phrase</b>'));
    }
    expect(worksheet, isNot(contains('App does not record the user')));
    expect(worksheet, isNot(contains('does not record user audio')));
    expect(iosPrivacy, contains('NSPrivacyCollectedDataTypeAudioData'));
  });

  test('photos stay undeclared while they never leave the device', () {
    expect(
      iosPrivacy,
      isNot(contains('NSPrivacyCollectedDataTypePhotosorVideos')),
    );
  });
}
