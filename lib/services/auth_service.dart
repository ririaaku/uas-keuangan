import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../config/firebase_config.dart';

class AppUser {
  final String uid;
  final String email;
  final String displayName;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
  });

  factory AppUser.fromFirebaseUser(User user) {
    final fallbackName = user.email?.split('@').first ?? 'Pengguna';
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: (user.displayName?.trim().isNotEmpty ?? false)
          ? user.displayName!.trim()
          : fallbackName,
    );
  }
}

class AuthService {
  static final StreamController<AppUser?> _demoController =
      StreamController<AppUser?>.broadcast();
  static AppUser? _demoUser;

  static AppUser? get currentUser {
    if (!useFirebase) return _demoUser;
    final user = FirebaseAuth.instance.currentUser;
    return user == null ? null : AppUser.fromFirebaseUser(user);
  }

  static Stream<AppUser?> authStateChanges() {
    if (!useFirebase) {
      return Stream<AppUser?>.multi((controller) {
        controller.add(_demoUser);
        final sub = _demoController.stream.listen(controller.add);
        controller.onCancel = sub.cancel;
      });
    }

    return FirebaseAuth.instance.authStateChanges().map(
          (user) => user == null ? null : AppUser.fromFirebaseUser(user),
        );
  }

  static Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim();
    if (!useFirebase) {
      _demoUser = AppUser(
        uid: 'demo-user',
        email: normalizedEmail,
        displayName: normalizedEmail.split('@').first,
      );
      _demoController.add(_demoUser);
      return _demoUser!;
    }

    final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw Exception('Gagal masuk. Silakan coba lagi.');
    }
    return AppUser.fromFirebaseUser(user);
  }

  static Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim();
    final normalizedName = name.trim();

    if (!useFirebase) {
      _demoUser = AppUser(
        uid: 'demo-user',
        email: normalizedEmail,
        displayName: normalizedName,
      );
      _demoController.add(_demoUser);
      return _demoUser!;
    }

    final credential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );

    final user = credential.user;
    if (user == null) {
      throw Exception('Gagal mendaftar. Silakan coba lagi.');
    }

    if (normalizedName.isNotEmpty) {
      try {
        await user.updateDisplayName(normalizedName);
        await user.reload();
      } catch (_) {
        // Tetap lanjutkan meskipun pembaruan displayName gagal.
      }
    }

    final refreshed = FirebaseAuth.instance.currentUser ?? user;
    return AppUser.fromFirebaseUser(refreshed);
  }

  static Future<void> signOut() async {
    if (!useFirebase) {
      _demoUser = null;
      _demoController.add(null);
      return;
    }

    await FirebaseAuth.instance.signOut();
  }

  static void setDemoUserForTest(AppUser? user) {
    _demoUser = user;
    _demoController.add(user);
  }

  static String formatError(Object error) {
    if (error is FirebaseException) {
      final code = error.code.replaceFirst('auth/', '');
      switch (code) {
        case 'invalid-email':
          return 'Format email tidak valid.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email atau kata sandi salah.';
        case 'email-already-in-use':
          return 'Email sudah terdaftar. Silakan masuk.';
        case 'weak-password':
          return 'Kata sandi terlalu lemah (minimal 6 karakter).';
        case 'network-request-failed':
          return 'Koneksi internet bermasalah. Coba lagi.';
        case 'configuration-not-found':
        case 'operation-not-allowed':
          return 'Fitur login Email/Password belum diaktifkan di Firebase Console (Authentication → Sign-in method → Email/Password).';
        case 'unauthorized-domain':
          return 'Domain ini belum diizinkan di Firebase Authentication (Authorized domains).';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';
        default:
          final msg = error.message?.trim();
          if (msg != null && msg.isNotEmpty && msg != 'Error') {
            return '$msg ($code)';
          }
          return 'Gagal autentikasi ($code). Pastikan Email/Password sudah aktif di Firebase Console.';
      }
    }

    final raw = error.toString().replaceFirst('Exception: ', '').trim();
    if (raw.isEmpty || raw == 'Error') {
      return 'Gagal mendaftar/masuk. Pastikan Firebase Authentication (Email/Password) sudah diaktifkan di Firebase Console.';
    }
    return raw;
  }
}
