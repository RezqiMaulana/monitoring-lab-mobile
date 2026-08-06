class Komputer {
  final String id;
  final String kodePc;
  final String status; // 'Online', 'Offline', 'Maintenance'
  // Anda bisa menambahkan field lain nanti seperti ip_address, lab_id, dll.

  Komputer({
    required this.id,
    required this.kodePc,
    required this.status,
  });

  // Fungsi untuk mengubah format JSON dari Supabase menjadi Object Dart
  factory Komputer.fromJson(Map<String, dynamic> json) {
    return Komputer(
      id: json['id'].toString(), // Pastikan jadi String apapun tipe aslinya (UUID/Int)
      kodePc: json['kode_pc'] ?? 'Unknown',
      status: json['status'] ?? 'Offline',
    );
  }
}