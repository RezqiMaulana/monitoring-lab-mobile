import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../authentication/providers/auth_provider.dart';
import '../../../../models/riwayat_model.dart';
import 'dart:async';

// 1. Repository
class RiwayatRepository {
  final SupabaseClient _supabase;
  RiwayatRepository(this._supabase);

  Future<List<Riwayat>> fetchRiwayat({String searchQuery = ''}) async {
    // AWAL: Mulai query dengan .select()
    var query = _supabase.from('riwayat_status').select();

    // FILTER: Tambahkan ilike HANYA jika ada teks pencarian
    // Filter harus diletakkan SEBELUM order dan limit
    if (searchQuery.isNotEmpty) {
      query = query.ilike('kode_pc', '%$searchQuery%');
    }

    // AKHIR: Tambahkan order & limit, lalu tunggu hasilnya dengan await
    final data = await query.order('created_at', ascending: false).limit(50);
    
    return data.map((json) => Riwayat.fromJson(json)).toList();
  }
}

// 2. Provider Repository
final riwayatRepositoryProvider = Provider<RiwayatRepository>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return RiwayatRepository(supabase);
});

// 3. State Management Pencarian (Arsitektur Notifier Modern)
class RiwayatSearchQuery extends Notifier<String> {
  Timer? _debounceTimer; // Variabel penyimpan timer

  @override
  String build() => ''; 

  void ubahPencarian(String teks) {
    // 1. Batalkan timer sebelumnya jika admin masih mengetik
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();

    // 2. Buat timer baru. State baru akan berubah jika admin diam selama 500ms
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      state = teks; // Ini yang memicu fetch ulang dari Supabase
    });
  }
}

final riwayatSearchQueryProvider = NotifierProvider<RiwayatSearchQuery, String>(() {
  return RiwayatSearchQuery();
});

// 4. Provider Data Riwayat (Otomatis memantau RiwayatSearchQuery)
final riwayatListProvider = FutureProvider.autoDispose<List<Riwayat>>((ref) async {
  final repo = ref.watch(riwayatRepositoryProvider);
  final searchQuery = ref.watch(riwayatSearchQueryProvider);
  
  return repo.fetchRiwayat(searchQuery: searchQuery);
});