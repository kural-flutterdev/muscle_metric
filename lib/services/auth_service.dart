import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal() {
    _ensurePluginInitialized().catchError((e) {
      debugPrint('GoogleSignIn background initialize note: $e');
    });
  }

  static const String serverClientId =
      '932424554380-gtbfa086nshpecujefp47mdhi7acdpha.apps.googleusercontent.com';

  bool _initialized = false;
  Future<void>? _initFuture;

  FirebaseAuth? get _auth {
    try {
      if (Firebase.apps.isNotEmpty) {
        return FirebaseAuth.instance;
      }
    } catch (_) {}
    return null;
  }

  Future<void> _ensurePluginInitialized() async {
    if (_initialized) return;
    if (kIsWeb ||
        !(defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      _initialized = true;
      return;
    }

    _initFuture ??= () async {
      try {
        await GoogleSignIn.instance.initialize(
          serverClientId: serverClientId,
        );
        _initialized = true;
      } catch (e) {
        debugPrint('GoogleSignIn initialize warning: $e');
      }
    }();
    await _initFuture;
  }

  Stream<User?> get authStateChanges =>
      _auth?.authStateChanges() ?? const Stream<User?>.empty();
  User? get currentUser => _auth?.currentUser;

  Future<UserCredential?> signInWithGoogle() async {
    final auth = _auth;
    if (auth == null) {
      debugPrint('FirebaseAuth is not available.');
      return null;
    }

    try {
      if (kIsWeb) {
        final GoogleAuthProvider authProvider = GoogleAuthProvider();
        return await auth.signInWithPopup(authProvider);
      } else if (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS) {
        await _ensurePluginInitialized();

        final GoogleSignInAccount googleUser =
            await GoogleSignIn.instance.authenticate();
        final GoogleSignInAuthentication googleAuth = googleUser.authentication;

        if (googleAuth.idToken == null) {
          debugPrint('GoogleSignIn: No idToken received. Ensure serverClientId is set correctly.');
          throw FirebaseAuthException(
            code: 'ERROR_MISSING_GOOGLE_ID_TOKEN',
            message: 'Google Sign-In completed but no ID token was returned.',
          );
        }

        final AuthCredential credential = GoogleAuthProvider.credential(
          idToken: googleAuth.idToken,
        );

        return await auth.signInWithCredential(credential);
      } else {
        // Windows or unsupported desktop: sign in anonymously as fallback
        try {
          return await auth.signInAnonymously();
        } catch (_) {
          return null;
        }
      }
    } on GoogleSignInException catch (e) {
      debugPrint('GoogleSignInException: ${e.code} - ${e.description}');
      if (e.code == GoogleSignInExceptionCode.canceled) {
        // User deliberately canceled the sign-in modal/picker
        return null;
      }
      rethrow;
    } catch (e) {
      debugPrint('Error during Google Sign-In: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.macOS)) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (e) {
      debugPrint('Google Sign-In signOut error: $e');
    }

    final auth = _auth;
    if (auth != null) {
      try {
        await auth.signOut();
      } catch (e) {
        debugPrint('FirebaseAuth signOut error: $e');
      }
    }
  }
}
