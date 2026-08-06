class Riwayat {
  final String id;
  final String kodePc;
  final String aktivitas; // Contoh: "Status diubah menjadi Maintenance"
  final DateTime createdAt;

  Riwayat({
    required this.id,
    required this.kodePc,
    required this.aktivitas,
    required this.createdAt,
  });

  factory Riwayat.fromJson(Map<String, dynamic> json) {
    return Riwayat(
      id: json['id'].toString(),
      // SESUAIKAN KEY DI BAWAH INI DENGAN NAMA KOLOM DI TABEL DATABASE ANDA
      kodePc: json['kode_pc'] ?? 'Unknown PC',
      aktivitas: json['aktivitas'] ?? 'Melakukan perubahan',
      // Supabase menyimpan waktu dalam format ISO 8601 string
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }
}