import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart' as meta;

class FacebookOAuthClient {
  FacebookOAuthClient._();

  static const _configuration = MethodChannel(
    'hangul_sori/facebook_configuration',
  );

  static FacebookAuthProvider get webProvider =>
      FacebookAuthProvider()
        ..setCustomParameters({'auth_type': 'reauthenticate'});

  static bool get _native =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  static Future<bool> _configured() async =>
      _native &&
      (await _configuration.invokeMethod<bool>('isConfigured') ?? false);

  static Future<AuthCredential?> nativeCredential({
    required String rawNonce,
    required String nonceHash,
    bool fresh = false,
  }) async {
    if (!await _configured()) {
      throw FirebaseAuthException(code: 'facebook-not-configured');
    }
    if (fresh) await meta.FacebookAuth.instance.logOut();
    final result = await meta.FacebookAuth.instance.login(
      permissions: const ['public_profile'],
      loginTracking: meta.LoginTracking.limited,
      nonce: nonceHash,
    );
    return credentialFromResult(
      result,
      rawNonce: rawNonce,
      nonceHash: nonceHash,
    );
  }

  @visibleForTesting
  static OAuthCredential? credentialFromResult(
    meta.LoginResult result, {
    required String rawNonce,
    required String nonceHash,
  }) {
    if (result.status == meta.LoginStatus.cancelled) return null;
    final token = result.accessToken;
    if (result.status != meta.LoginStatus.success ||
        token == null ||
        token.tokenString.isEmpty) {
      throw FirebaseAuthException(code: 'facebook-login-failed');
    }
    if (token is meta.LimitedToken) {
      if (token.nonce != nonceHash) {
        throw FirebaseAuthException(code: 'invalid-credential');
      }
      return OAuthProvider('facebook.com')
          .credential(idToken: token.tokenString, rawNonce: rawNonce);
    }
    return FacebookAuthProvider.credential(token.tokenString);
  }

  static Future<void> signOut() async {
    if (await _configured()) await meta.FacebookAuth.instance.logOut();
  }
}
