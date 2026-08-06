import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';

// 1. Menggunakan AsyncNotifier (Arsitektur Modern Riverpod 2.x)
class LoginController extends AsyncNotifier<void> {
  
  @override
  FutureOr<void> build() {
    // Inisialisasi state awal (kosong)
  }

  Future<bool> login(String email, String password) async {
    // Set state ke loading
    state = const AsyncLoading();

    // AsyncValue.guard adalah fitur ajaib Riverpod!
    // Ia akan otomatis menjalankan try-catch. 
    // Jika sukses -> state jadi AsyncData
    // Jika gagal -> state jadi AsyncError
    state = await AsyncValue.guard(() async {
      final authRepo = ref.read(authRepositoryProvider); // ref sudah otomatis tersedia!
      await authRepo.login(email: email, password: password);
    });

    // Kembalikan nilai true jika tidak ada error
    return !state.hasError;
  }
}

// 2. Provider modern menggunakan AsyncNotifierProvider
final loginControllerProvider = AsyncNotifierProvider<LoginController, void>(() {
  return LoginController();
});