import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../monitoring/providers/komputer_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Pantau aliran data realtime
    final komputerStream = ref.watch(realtimeKomputerProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
        elevation: 0,
      ),
      body: komputerStream.when(
        // 1. KONDISI LOADING (Skeleton bisa ditaruh di sini nantinya)
        loading: () => const Center(child: CircularProgressIndicator()),
        
        // 2. KONDISI ERROR
        error: (error, stack) => Center(
          child: Text('Gagal memuat data:\n$error', textAlign: TextAlign.center),
        ),
        
        // 3. KONDISI SUKSES (Data tersedia)
        data: (komputerList) {
          // Kalkulasi Statistik secara instan
          final totalPc = komputerList.length;
          final online = komputerList.where((pc) => pc.status.toLowerCase() == 'online').length;
          final offline = komputerList.where((pc) => pc.status.toLowerCase() == 'offline').length;
          final maintenance = komputerList.where((pc) => pc.status.toLowerCase() == 'maintenance').length;

          return RefreshIndicator(
            onRefresh: () async => ref.refresh(realtimeKomputerProvider),
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // Kartu Utama (Total PC)
                _buildMainCard(context, totalPc),
                const SizedBox(height: 16),
                
                // Grid Kartu Status
                Row(
                  children: [
                    Expanded(child: _buildStatusCard(context, 'Online', online, Colors.green.shade400, Icons.check_circle)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildStatusCard(context, 'Offline', offline, Colors.red.shade400, Icons.cancel)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildStatusCard(context, 'Maintenance', maintenance, Colors.amber.shade500, Icons.build_circle)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildStatusCard(context, 'Total Lab', 5, Colors.blue.shade400, Icons.meeting_room)), // Hardcode sementara
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Widget Bantuan: Kartu Utama
  Widget _buildMainCard(BuildContext context, int total) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total Komputer Terdaftar', style: TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 8),
          Text('$total Unit', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // Widget Bantuan: Kartu Status (Glassmorphism ringan)
  Widget _buildStatusCard(BuildContext context, String title, int count, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('$count', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
        ],
      ),
    );
  }
}