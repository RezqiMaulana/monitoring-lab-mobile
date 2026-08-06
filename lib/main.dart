import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/app_router.dart';

Future<void> main() async {
  // Wajib dipanggil sebelum inisialisasi plugin apa pun
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi koneksi ke Backend Web Anda
  // TODO: Nanti kita akan ganti dengan URL dan KEY asli Anda
  await Supabase.initialize(
    url: 'https://cvojgdzvjbursubuhtmg.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImN2b2pnZHp2amJ1cnN1YnVodG1nIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODQ4MzI1NjYsImV4cCI6MjEwMDQwODU2Nn0.CnXIMxY3A3TXiEsQm1ij6nYLWQ5Nar5FGjJtlWnTIgQ',
  );

  // ProviderScope adalah "jantung" dari Riverpod
  runApp(
    const ProviderScope(
      child: LabMonitorApp(),
    ),
  );
}

class LabMonitorApp extends StatelessWidget {
  const LabMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'LabMonitor Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}