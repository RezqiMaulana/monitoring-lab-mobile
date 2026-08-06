import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'komputer_provider.dart';

// Controller modern menggunakan AsyncNotifier
class KomputerController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    // State awal
  }

  // Fungsi yang dipanggil dari UI
  Future<bool> updateStatus(String id, String statusBaru) async {
    state = const AsyncLoading(); // Tampilkan loading
    
    state = await AsyncValue.guard(() async {
      final repo = ref.read(komputerRepositoryProvider);
      await repo.updateStatusKomputer(id, statusBaru);
    });

    return !state.hasError; // Kembalikan true jika sukses
  }

  // Controller untuk Tambah PC
  Future<bool> tambahKomputer(String kodePc, String status) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(komputerRepositoryProvider);
      await repo.tambahKomputer(kodePc, status);
    });
    return !state.hasError;
  }

  // Controller untuk Hapus PC
  Future<bool> hapusKomputer(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(komputerRepositoryProvider);
      await repo.hapusKomputer(id);
    });
    return !state.hasError;
  }
}

final komputerControllerProvider = AsyncNotifierProvider<KomputerController, void>(() {
  return KomputerController();
});