import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart' as meta;
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/services/account/facebook_oauth_client.dart';

void main() {
  OAuthCredential? credential(meta.LoginResult result) =>
      FacebookOAuthClient.credentialFromResult(
        result,
        rawNonce: 'raw',
        nonceHash: 'expected-hash',
      );

  meta.LoginResult limited(String signedNonce) => meta.LoginResult(
    status: meta.LoginStatus.success,
    accessToken: meta.LimitedToken(
      userId: 'user',
      userName: 'Name',
      userEmail: null,
      nonce: signedNonce,
      tokenString: 'oidc-token',
    ),
  );

  test('Limited Login uses the ID token and original raw nonce', () {
    final result = credential(limited('expected-hash'))!;
    expect(result.providerId, 'facebook.com');
    expect(result.idToken, 'oidc-token');
    expect(result.rawNonce, 'raw');
    expect(result.accessToken, isNull);
    expect(
      () => credential(limited('old-request')),
      throwsA(isA<FirebaseAuthException>()),
    );
  });

  test(
    'Classic Login uses its access token and cancellation yields no credential',
    () {
      final result = credential(
        meta.LoginResult(
          status: meta.LoginStatus.success,
          accessToken: meta.ClassicToken(
            declinedPermissions: [],
            grantedPermissions: ['public_profile'],
            userId: 'user',
            expires: DateTime.utc(2030),
            tokenString: 'access-token',
            applicationId: '123',
          ),
        ),
      )!;
      expect(result.accessToken, 'access-token');
      expect(result.idToken, isNull);
      expect(
        credential(meta.LoginResult(status: meta.LoginStatus.cancelled)),
        isNull,
      );
      expect(
        () => credential(meta.LoginResult(status: meta.LoginStatus.failed)),
        throwsA(isA<FirebaseAuthException>()),
      );
    },
  );
}
