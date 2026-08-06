import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../models/komputer_model.dart';

class KomputerRepository {
  final SupabaseClient _supabase;

  KomputerRepository(this._supabase);

  // STREAM REALTIME: Akan otomatis bereaksi setiap ada INSERT, UPDATE, DELETE di tabel 'komputer'
  Stream<List<Komputer>> streamKomputer() {
    // Pastikan 'komputer' adalah nama tabel Anda yang sebenarnya
    // primaryKey wajib diisi dengan primary key tabel Anda (biasanya 'id')
    return _supabase.from('komputer').stream(primaryKey: ['id']).map((data) {
      return data.map((json) => Komputer.fromJson(json)).toList();
    });
  }

  // Fungsi untuk mengubah status komputer
  Future<void> updateStatusKomputer(String id, String statusBaru) async {
    await _supabase
        .from('komputer')
        .update({'status': statusBaru})
        .eq('id', id); // Cari PC berdasarkan ID
  }

  // Fungsi untuk menambah komputer baru (Create)
  Future<void> tambahKomputer(String kodePc, String status) async {
    await _supabase.from('komputer').insert({
      'kode_pc': kodePc,
      'status': status,
      // Jika di database Anda ada kolom lain yang wajib (NOT NULL) seperti lab_id, tambahkan di sini.
    });
  }

  // Fungsi untuk menghapus komputer (Delete)
  Future<void> hapusKomputer(String id) async {
    await _supabase.from('komputer').delete().eq('id', id);
  }
}