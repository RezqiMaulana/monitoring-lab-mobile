import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/komputer_provider.dart';
import '../../../../models/komputer_model.dart';
import '../widgets/detail_pc_bottom_sheet.dart';
import '../providers/komputer_controller.dart';

class MonitoringScreen extends ConsumerWidget {
  const MonitoringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // KEAJAIBAN RIVERPOD: Kita menggunakan provider yang SAMA dengan Dashboard
    final komputerStream = ref.watch(realtimeKomputerProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Monitor PC', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Fitur pencarian akan kita buat nanti
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Fitur pencarian segera hadir')),
              );
            },
          ),
        ],
      ),
      body: komputerStream.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
        data: (komputerList) {
          if (komputerList.isEmpty) {
            return _buildEmptyState(context);
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: komputerList.length,
            itemBuilder: (context, index) {
              final pc = komputerList[index];
              return _buildPcCard(context, pc);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _tampilkanDialogTambah(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Tambah PC'),
      ),
    );
  }

  void _tampilkanDialogTambah(BuildContext context, WidgetRef ref) {
    final kodeController = TextEditingController();
    String selectedStatus = 'Offline';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Tambah PC Baru'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: kodeController,
                  decoration: const InputDecoration(
                    labelText: 'Kode PC (Misal: PC-LAB1-01)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Status Awal'),
                  items: ['Online', 'Offline', 'Maintenance'].map((status) {
                    return DropdownMenuItem(value: status, child: Text(status));
                  }).toList(),
                  onChanged: (val) => setState(() => selectedStatus = val!),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              FilledButton(
                onPressed: () async {
                  if (kodeController.text.isEmpty) return;
                  Navigator.pop(context); // Tutup dialog dulu
                  
                  final success = await ref.read(komputerControllerProvider.notifier)
                      .tambahKomputer(kodeController.text, selectedStatus);
                  
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('PC Berhasil Ditambahkan'), backgroundColor: Colors.green),
                    );
                  }
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  // Desain Kartu PC yang Modern & Clean
  Widget _buildPcCard(BuildContext context, Komputer pc) {
    // Menentukan warna dan ikon berdasarkan status
    Color statusColor;
    IconData statusIcon;
    
    switch (pc.status.toLowerCase()) {
      case 'online':
        statusColor = Colors.green.shade400;
        statusIcon = Icons.check_circle;
        break;
      case 'offline':
        statusColor = Colors.red.shade400;
        statusIcon = Icons.cancel;
        break;
      case 'maintenance':
        statusColor = Colors.amber.shade500;
        statusIcon = Icons.build_circle;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help_outline;
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.withOpacity(0.2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          // Tampilkan Bottom Sheet saat kartu di klik
          showModalBottomSheet(
            context: context,
            isScrollControlled: true, // Agar bottom sheet tidak terlalu kerdil
            backgroundColor: Colors.transparent, // Agar rounded corner di atas terlihat
            builder: (context) => DetailPcBottomSheet(pc: pc),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Ikon Status
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(statusIcon, color: statusColor, size: 28),
              ),
              const SizedBox(width: 16),
              
              // Informasi PC
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pc.kodePc,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Status: ${pc.status}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Panah ke kanan
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }

  // Tampilan jika data kosong
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.desktop_access_disabled, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'Belum ada data PC',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}