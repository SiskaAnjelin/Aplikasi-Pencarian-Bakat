
// ------------------------------------------------------------------
// FILE UTAMA APLIKASI (ENTRY POINT)
// Mengatur inisialisasi Supabase, tema global, dan daftar route halaman
// ------------------------------------------------------------------

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pages/splash_page.dart';
import 'pages/login_page.dart';

// Halaman-halaman untuk role Siswa
import 'siswa/dashboard_siswa_page.dart';
import 'siswa/daftar_bakat_page.dart' as siswa_daftar;
import 'siswa/detail_bakat_page.dart' as siswa_detail;
import 'siswa/detail_jadwal_page.dart' as siswa_jadwal;
import 'siswa/profil_siswa_page.dart' as siswa_profil;
import 'siswa/tambah_bakat_page.dart';
import 'siswa/bakat_saya_page.dart';

// Halaman-halaman untuk role Guru (Juri)
import 'guru/dashboard_guru_page.dart' as guru;
import 'guru/data_siswa_page.dart';
import 'guru/detail_bakat_page.dart' as guru_detail;
import 'guru/detail_jadwal_page.dart' as guru_jadwal;
import 'guru/penilaian_bakat_page.dart';
import 'guru/riwayat_kegiatan_page.dart';
import 'guru/profil_guru_page.dart';
import 'guru/bidang_keahlian_page.dart';

// Halaman-halaman untuk role Admin
import 'admin/dashboard_admin_page.dart';
import 'admin/detail_jadwal_page.dart' as admin_jadwal;
import 'admin/kelola_siswa_page.dart';
import 'admin/tambah_siswa_page.dart';
import 'admin/kelola_guru_page.dart';
import 'admin/laporan_page.dart';

// ------------------------------------------------------------------
// Inisialisasi awal saat aplikasi pertama kali dijalankan
// ------------------------------------------------------------------

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Koneksikan project Flutter ke backend database Supabase
  await Supabase.initialize(
    url: 'https://cegepyuqjdzqrjfpjavz.supabase.co',
    anonKey: 'sb_publishable_GxKryo3tQ-maRVb6Pm83Vg_lGv40ARA',
  );

  runApp(const NiskalaApp());
}

// ------------------------------------------------------------------
// Root widget: Mengatur konfigurasi tema dan navigasi (routes)
// ------------------------------------------------------------------

class NiskalaApp extends StatelessWidget {
  const NiskalaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Niskala - Aplikasi Pencarian Bakat',
      debugShowCheckedModeBanner: false,

      // Konfigurasi tema warna utama (ungu lembut)
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C5CFF),
        ),
        scaffoldBackgroundColor: Colors.white,
      ),

      // Halaman pertama yang muncul adalah Splash Screen
      home: const SplashPage(),

      // Daftar rute navigasi antar halaman (Siswa, Guru, Admin)
      routes: {
        '/login': (context) => const LoginPage(),

        // --- RUTE SISWA ---
        '/dashboard_siswa': (context) => const DashboardSiswaPage(),
        '/daftar_bakat': (context) => const siswa_daftar.DaftarBakatPage(),
        '/detail_bakat': (context) => const siswa_detail.DetailBakatPage(),
        '/tambah_bakat': (context) => const TambahBakatPage(),
        '/detail_jadwal_siswa': (context) =>
            const siswa_jadwal.DetailJadwalPage(),
        '/riwayat_bakat': (context) => const BakatSayaPage(),
        '/bakat_saya': (context) => const BakatSayaPage(),
        '/profil_siswa': (context) => const siswa_profil.ProfilSiswaPage(),

        // --- RUTE GURU ---
        '/dashboard_guru': (context) => const guru.DashboardGuruPage(),
        '/data_siswa': (context) => const DataSiswaPage(),
        '/guru_detail': (context) => const guru_detail.DetailBakatGuruPage(),
        '/detail_bakat_guru': (context) =>
            const guru_detail.DetailBakatGuruPage(),
        '/penilaian_bakat': (context) => const PenilaianBakatPage(),
        '/riwayat': (context) => const RiwayatKegiatanPage(),
        '/riwayat_kegiatan': (context) => const RiwayatKegiatanPage(),

        // Detail jadwal khusus Guru
        // ID jadwal dikirim melalui arguments dari halaman sebelumnya.
        '/detail_jadwal_guru': (context) =>
            const guru_jadwal.DetailJadwalPage(),

        '/profil_guru': (context) => const ProfilGuruPage(),
        '/bidang_keahlian': (context) => const BidangKeahlianPage(),
        '/bidang-keahlian': (context) => const BidangKeahlianPage(),

        // --- RUTE ADMIN ---
        '/dashboard_admin': (context) => const DashboardAdminPage(),
        '/detail_jadwal': (context) =>
            const admin_jadwal.DetailJadwalPage(),
        '/kelola_siswa': (context) =>
            const KelolaSiswaPage(standalone: true),
        '/tambah_siswa': (context) => const TambahSiswaPage(),
        '/kelola_guru': (context) =>
            const KelolaGuruPage(standalone: true),
        '/laporan': (context) => const LaporanPage(standalone: true),
      },
    );
  }
}
