import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/providers/auth_provider.dart';
import '../repositories/komputer_repository.dart';
import '../../../../models/komputer_model.dart';

// Provider untuk Repository
final komputerRepositoryProvider = Provider<KomputerRepository>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return KomputerRepository(supabase);
});

// StreamProvider: Inilah nyawa realtime aplikasi kita!
final realtimeKomputerProvider = StreamProvider.autoDispose<List<Komputer>>((ref) {
  final repo = ref.watch(komputerRepositoryProvider);
  return repo.streamKomputer();
});