import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Jangan lupa sesuaikan path import ini jika berbeda
import '../providers/riwayat_provider.dart';
import 'package:intl/intl.dart'; // Untuk format tanggal (jalankan: flutter pub add intl)

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Pantau status data riwayat
    final riwayatState = ref.watch(riwayatListProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Riwayat Sistem', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            // Kolom Pencarian (Search)
            child: TextField(
              onChanged: (value) {
                // CARA MODERN: Panggil fungsi ubahPencarian dari Notifier
                ref.read(riwayatSearchQueryProvider.notifier).ubahPencarian(value);
              },
              decoration: InputDecoration(
                hintText: 'Cari berdasarkan Kode PC...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
        ),
      ),
      body: riwayatState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Gagal memuat riwayat:\nCek nama tabel Anda!')),
        data: (riwayatList) {
          if (riwayatList.isEmpty) {
            return const Center(
              child: Text('Tidak ada riwayat aktivitas ditemukan.', style: TextStyle(color: Colors.grey)),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.refresh(riwayatListProvider),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: riwayatList.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = riwayatList[index];
                
                // Format tanggal menjadi rapi, cth: 12 Okt 2023, 14:30
                // Pastikan Anda sudah "flutter pub add intl" di terminal
                final dateFormatted = DateFormat('dd MMM yyyy, HH:mm').format(item.createdAt);

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: Icon(Icons.history, color: Theme.of(context).colorScheme.onPrimaryContainer),
                  ),
                  title: Text(item.kodePc, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(item.aktivitas),
                      const SizedBox(height: 4),
                      Text(dateFormatted, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}