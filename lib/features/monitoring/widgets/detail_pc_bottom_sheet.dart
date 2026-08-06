import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../models/komputer_model.dart';
import '../providers/komputer_controller.dart';

class DetailPcBottomSheet extends ConsumerStatefulWidget {
  final Komputer pc;

  const DetailPcBottomSheet({super.key, required this.pc});

  @override
  ConsumerState<DetailPcBottomSheet> createState() => _DetailPcBottomSheetState();
}

class _DetailPcBottomSheetState extends ConsumerState<DetailPcBottomSheet> {
  late String _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.pc.status; // Set status awal sesuai data saat ini
  }

  Future<void> _simpanPerubahan() async {
    if (_selectedStatus == widget.pc.status) {
      Navigator.pop(context); // Tutup jika tidak ada perubahan
      return;
    }

    // Panggil controller
    final success = await ref.read(komputerControllerProvider.notifier)
        .updateStatus(widget.pc.id, _selectedStatus);

    if (success && mounted) {
      Navigator.pop(context); // Tutup Bottom Sheet
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status berhasil diperbarui!'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> _konfirmasiHapus(BuildContext context) async {
    // Tampilkan dialog konfirmasi Material 3
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Komputer?'),
        content: Text('Apakah Anda yakin ingin menghapus ${widget.pc.kodePc} secara permanen?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await ref.read(komputerControllerProvider.notifier).hapusKomputer(widget.pc.id);
      if (success && mounted) {
        Navigator.pop(context); // Tutup Bottom Sheet
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Komputer berhasil dihapus'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final updateState = ref.watch(komputerControllerProvider);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min, // Sesuaikan tinggi dengan isi
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar (Garis kecil di atas bottom sheet)
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            
            // Info Singkat PC
            Text('Detail Komputer', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
            Text(widget.pc.kodePc, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),

            // Pilihan Status (Segmented Button khas Material 3)
            const Text('Ubah Status:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Online', label: Text('Online'), icon: Icon(Icons.check_circle_outline)),
                ButtonSegment(value: 'Offline', label: Text('Offline'), icon: Icon(Icons.cancel_outlined)),
                ButtonSegment(value: 'Maintenance', label: Text('Maint.'), icon: Icon(Icons.build_circle_outlined)),
              ],
              selected: {_selectedStatus},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() {
                  _selectedStatus = newSelection.first;
                });
              },
              style: SegmentedButton.styleFrom(
                selectedForegroundColor: Colors.white,
                selectedBackgroundColor: _getColorForStatus(_selectedStatus),
              ),
            ),
            const SizedBox(height: 32),

            // Tombol Simpan
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: updateState.isLoading ? null : _simpanPerubahan,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: updateState.isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Simpan Perubahan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: updateState.isLoading ? null : () => _konfirmasiHapus(context),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text('Hapus Komputer', style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fungsi helper untuk warna tombol
  Color _getColorForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'online': return Colors.green.shade500;
      case 'offline': return Colors.red.shade500;
      case 'maintenance': return Colors.amber.shade600;
      default: return Colors.blue;
    }
  }
}