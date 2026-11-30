
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfilSiswaPage extends StatefulWidget {
  const ProfilSiswaPage({super.key});

  @override
  State<ProfilSiswaPage> createState() => _ProfilSiswaPageState();
}

class _ProfilSiswaPageState extends State<ProfilSiswaPage> {
  // Palet warna
  static const Color purple = Color(0xFF6C5CFF);
  static const Color lightPurple = Color(0xFFEDEBFF);
  static const Color darkPurple = Color(0xFF29264F);
  static const Color yellow = Color(0xFFFFC857);
  static const Color green = Color(0xFF75C9A5);
  static const Color red = Color(0xFFF28B91);
  static const Color background = Color(0xFFF5F5FA);

  // Data profil siswa
  late Future<Map<String, dynamic>?> dataFuture;

  @override
  void initState() {
    super.initState();
    dataFuture = ambilDataSiswa();
  }

  // =====================================
  // QUERY SUPABASE
  // =====================================

  Future<Map<String, dynamic>?> ambilDataSiswa() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user == null) return null;

    final data = await supabase
        .from('siswa')
        .select('id_siswa, nama_siswa, kelas, foto_profil')
        .eq('user_id', user.id)
        .maybeSingle();

    debugPrint('UID SISWA: ${user.id}');
    debugPrint('DATA SISWA: $data');

    return data;
  }

  // Mengubah data kosong menjadi tanda strip
  String nilai(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return '-';
    }
    return value.toString();
  }

  // =====================================
  // FOTO PROFIL SISWA
  // =====================================

  Widget fotoProfil(String? url) {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: 3,
        ),
      ),
      child: ClipOval(
        child: url != null && url.trim().isNotEmpty
            ? Image.network(
                url,
                width: 68,
                height: 68,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, __, ___) => fotoDefault(),
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return const Center(
                    child: CircularProgressIndicator(
                      color: purple,
                      strokeWidth: 2,
                    ),
                  );
                },
              )
            : fotoDefault(),
      ),
    );
  }

  Widget fotoDefault() {
    return Container(
      color: lightPurple,
      child: const Icon(
        Icons.person,
        size: 38,
        color: purple,
      ),
    );
  }

  // =====================================
  // INFORMASI PRIBADI
  // =====================================

  Widget infoItem(
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: lightPurple,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: purple,
              size: 19,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: darkPurple,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // MENU PROFIL
  // =====================================

  Widget menuItem(
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
      ),
      leading: Icon(
        icon,
        color: purple,
        size: 20,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          color: darkPurple,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: purple,
        size: 20,
      ),
      onTap: onTap,
    );
  }

  // =====================================
  // KONFIRMASI LOGOUT
  // =====================================

  Future<void> konfirmasiKeluar() async {
    final hasil = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),

        title: const Text(
          'Konfirmasi Keluar',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: darkPurple,
          ),
        ),

        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun?',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13),
        ),

        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(
          16, 10, 16, 20,
        ),

        actions: [
          SizedBox(
            width: 95,
            height: 38,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Batal',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(width: 8),

          SizedBox(
            width: 95,
            height: 38,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: red,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Keluar',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (hasil == true) {
      try {
        await Supabase.instance.client.auth.signOut();

        if (!mounted) return;

        Navigator.pushNamedAndRemoveUntil(
          context,
          '/login',
          (route) => false,
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal keluar: $e'),
            backgroundColor: red,
          ),
        );
      }
    }
  }

  // =====================================
  // BOTTOM NAVIGATION ITEM
  // =====================================

  Widget navItem(
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool active = false,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 19,
              color: active ? purple : Colors.grey.shade400,
            ),

            const SizedBox(height: 3),

            Text(
              title,
              maxLines: 1,
              style: TextStyle(
                fontSize: 9,
                color: active ? purple : Colors.grey.shade400,
                fontWeight: active
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // REFRESH DATA PROFIL
  // =====================================

  Future<void> refreshData() async {
    final future = ambilDataSiswa();

    setState(() {
      dataFuture = future;
    });

    await future;
  }

  // =====================================
  // BOTTOM NAVIGATION
  // =====================================

  Widget buildBottomNavigation() {
    return SafeArea(
      top: false,
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: Colors.grey.shade200,
              width: 1,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            navItem(
              Icons.home_filled,
              'Beranda',
              () {
                Navigator.pushReplacementNamed(
                  context,
                  '/dashboard_siswa',
                );
              },
            ),

            navItem(
              Icons.library_books_outlined,
              'Bakat',
              () {
                Navigator.pushReplacementNamed(
                  context,
                  '/daftar_bakat',
                );
              },
            ),

            navItem(
              Icons.history_rounded,
              'Riwayat',
              () {
                Navigator.pushReplacementNamed(
                  context,
                  '/riwayat_bakat',
                );
              },
            ),

            navItem(
              Icons.person_outline,
              'Profil',
              () {},
              active: true,
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // TAMPILAN UTAMA PROFIL SISWA
  // =====================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>?>(
          future: dataFuture,
          builder: (context, snapshot) {
            // Loading
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: purple,
                ),
              );
            }

            // Error
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Gagal mengambil data profil.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14),
                      ),

                      TextButton(
                        onPressed: refreshData,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final siswa = snapshot.data;

            // Data tidak ditemukan
            if (siswa == null) {
              return const Center(
                child: Text(
                  'Data siswa tidak ditemukan.',
                  style: TextStyle(fontSize: 14),
                ),
              );
            }

            final nama = nilai(siswa['nama_siswa']);
            final kelas = nilai(siswa['kelas']);
            final foto = siswa['foto_profil']?.toString();

            return RefreshIndicator(
              color: purple,
              onRefresh: refreshData,

              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),

                children: [
                  // HEADER
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: darkPurple,
                          size: 21,
                        ),
                      ),

                      const SizedBox(width: 5),

                      const Text(
                        'Profil Siswa',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: darkPurple,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // KARTU IDENTITAS SISWA
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: lightPurple,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        fotoProfil(foto),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                nama,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: darkPurple,
                                ),
                              ),

                              const SizedBox(height: 6),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                      BorderRadius.circular(20),
                                ),
                                child: Text(
                                  kelas,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: purple,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        const Icon(
                          Icons.star_rounded,
                          color: yellow,
                          size: 27,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // INFORMASI PRIBADI
                  const Text(
                    'Informasi Pribadi',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: darkPurple,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        infoItem(
                          Icons.person_outline,
                          'Nama Lengkap',
                          nama,
                        ),

                        const Divider(height: 1),

                        infoItem(
                          Icons.school_outlined,
                          'Kelas',
                          kelas,
                        ),

                        const Divider(height: 1),

                        infoItem(
                          Icons.email_outlined,
                          'Email Akun',
                          nilai(
                            Supabase.instance.client.auth.currentUser
                                ?.email,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // PENGATURAN PROFIL
                  const Text(
                    'Pengaturan Profil',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: darkPurple,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        menuItem(
                          Icons.auto_awesome_outlined,
                          'Bakat Saya',
                          () {
                            Navigator.pushNamed(
                              context,
                              '/daftar_bakat',
                            );
                          },
                        ),

                        const Divider(
                          height: 1,
                          indent: 45,
                        ),

                        menuItem(
                          Icons.calendar_month_outlined,
                          'Detail Jadwal',
                          () {
                            Navigator.pushNamed(
                              context,
                              '/detail_jadwal_siswa',
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // LOGOUT
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: konfirmasiKeluar,
                      icon: const Icon(
                        Icons.logout,
                        size: 18,
                      ),
                      label: const Text(
                        'Keluar dari Akun',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: red,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),

      // NAVBAR SAMA DENGAN DASHBOARD SISWA
      bottomNavigationBar: buildBottomNavigation(),
    );
  }
}
