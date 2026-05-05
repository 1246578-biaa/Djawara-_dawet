import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config.dart';
import '../get_started.dart';
import 'dashboard_admin.dart';
import 'produk_admin.dart';
import 'laporan_admin.dart';
import 'kelola_pengguna_admin.dart';
import 'detail_kasir_admin.dart';

class HalamanKasirAdmin extends StatefulWidget {
  const HalamanKasirAdmin({super.key});

  @override
  State<HalamanKasirAdmin> createState() => _HalamanKasirAdminState();
}

class _HalamanKasirAdminState extends State<HalamanKasirAdmin> {
  bool _isLoading = true;
  bool _expandSudahBayar = false;
  bool _expandBelumBayar = false;

  List _sudahBayar = [];
  List _belumBayar = [];

  int _diproses = 0;
  int _selesai = 0;
  int _dibatalkan = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ambilData();
    });
  }

  Future<void> _ambilData() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _sudahBayar = [];
        _belumBayar = [];
      });
    }

    try {
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final response = await http.get(
        Uri.parse(
          "${ApiConfig.baseUrl}/pesanan/get_konfirmasi.php?t=$timestamp",
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          if (mounted) {
            setState(() {
              _sudahBayar = data['sudah_bayar'] ?? [];
              _belumBayar = data['belum_bayar'] ?? [];
              _diproses = int.tryParse(data['diproses'].toString()) ?? 0;
              _selesai = int.tryParse(data['selesai'].toString()) ?? 0;
              _dibatalkan = int.tryParse(data['dibatalkan'].toString()) ?? 0;
              _isLoading = false;
            });
          }
        } else {
          if (mounted) setState(() => _isLoading = false);
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatRupiah(String nominalStr) {
    int nominal = int.tryParse(nominalStr) ?? 0;
    return nominal.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  void _prosesLogout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HalamanGetStarted()),
      (route) => false,
    );
  }

  Route<T> _animasiPindahHalaman<T>(Widget halamanTujuan) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => halamanTujuan,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 400),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER STANDAR ADMIN
            Container(
              color: const Color(0xFF019E35),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    "assets/global/logo_putih.png",
                    height: 45,
                    fit: BoxFit.contain,
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'pengguna') {
                        Navigator.push(
                          context,
                          _animasiPindahHalaman(
                            const HalamanKelolaPenggunaAdmin(),
                          ),
                        );
                      } else if (value == 'logout') {
                        _prosesLogout();
                      }
                    },
                    offset: const Offset(0, 45),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                    child: const Icon(
                      Icons.account_circle,
                      color: Colors.white,
                      size: 32,
                    ),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'pengguna',
                        child: Row(
                          children: const [
                            Icon(
                              Icons.manage_accounts,
                              color: Color(0xFF019E35),
                              size: 20,
                            ),
                            SizedBox(width: 10),
                            Text(
                              "Kelola Pengguna",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(),
                      PopupMenuItem(
                        value: 'logout',
                        child: Row(
                          children: const [
                            Icon(Icons.logout, color: Colors.red, size: 20),
                            SizedBox(width: 10),
                            Text(
                              "Logout",
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // SUB HEADER
            Container(
              color: const Color(0xFF025D20),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: const Text(
                "Kasir & Konfirmasi",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // KONTEN UTAMA
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF019E35),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _ambilData,
                      color: const Color(0xFF019E35),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildRingkasanHariIni(),
                            const SizedBox(height: 25),
                            _buildDaftarPesanan(
                              judul: "Menunggu Pembayaran",
                              icon: Icons.access_time_filled,
                              colorTheme: const Color(0xFFF97316),
                              dataList: _belumBayar,
                              isExpanded: _expandBelumBayar,
                              onExpandToggle: () => setState(
                                () => _expandBelumBayar = !_expandBelumBayar,
                              ),
                            ),
                            const SizedBox(height: 25),
                            _buildDaftarPesanan(
                              judul: "Sudah Dibayar (Perlu Konfirmasi)",
                              icon: Icons.check_circle,
                              colorTheme: const Color(0xFF019E35),
                              dataList: _sudahBayar,
                              isExpanded: _expandSudahBayar,
                              onExpandToggle: () => setState(
                                () => _expandSudahBayar = !_expandSudahBayar,
                              ),
                            ),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildRingkasanHariIni() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Ringkasan Hari Ini",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _kartuRingkasan(
                  "Diproses",
                  _diproses.toString(),
                  const Color(0xFFFFF7ED),
                  const Color(0xFFF97316),
                  Icons.sync,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _kartuRingkasan(
                  "Selesai",
                  _selesai.toString(),
                  const Color(0xFFF0FDF4),
                  const Color(0xFF019E35),
                  Icons.done_all,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _kartuRingkasan(
                  "Batal",
                  _dibatalkan.toString(),
                  const Color(0xFFFEF2F2),
                  const Color(0xFFDC2626),
                  Icons.cancel_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kartuRingkasan(
    String label,
    String jumlah,
    Color bgColor,
    Color textColor,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: bgColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: textColor, size: 28),
          const SizedBox(height: 8),
          Text(
            jumlah,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDaftarPesanan({
    required String judul,
    required IconData icon,
    required Color colorTheme,
    required List dataList,
    required bool isExpanded,
    required VoidCallback onExpandToggle,
  }) {
    final tampil = isExpanded ? dataList : dataList.take(3).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: colorTheme, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  judul,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: colorTheme,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colorTheme.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "${dataList.length}",
                  style: TextStyle(
                    color: colorTheme,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (dataList.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Text(
                "Tidak ada antrean pesanan.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            )
          else ...[
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ...tampil
                      .map((item) => _itemPesananCard(item, colorTheme))
                      .toList(),
                  if (dataList.length > 3)
                    InkWell(
                      onTap: onExpandToggle,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Colors.grey.shade100),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              isExpanded
                                  ? "Tampilkan Lebih Sedikit"
                                  : "Lihat Semua",
                              style: TextStyle(
                                color: colorTheme,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Icon(
                              isExpanded
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: colorTheme,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _itemPesananCard(dynamic item, Color themeColor) {
    String nama = item['nama_customer']?.toString() ?? 'Customer';
    String waktu = item['waktu']?.toString() ?? '-';
    String total = item['total']?.toString() ?? '0';
    String metode = item['metode']?.toString().toUpperCase() ?? 'CASH';
    String inisial = nama.isNotEmpty ? nama[0].toUpperCase() : "?";

    return InkWell(
      onTap: () {
        // FIX SUPER: Begitu kembali dari halaman detail, PASTI di-refresh
        Navigator.push(
          context,
          _animasiPindahHalaman(HalamanDetailKasirAdmin(dataPesanan: item)),
        ).then((_) {
          _ambilData();
        });
      },
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: themeColor.withOpacity(0.15),
              radius: 22,
              child: Text(
                inisial,
                style: TextStyle(
                  color: themeColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nama,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 12,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        waktu,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          metode,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "Rp ${_formatRupiah(total)}",
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  "Cek Detail >",
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFF019E35),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: const BoxDecoration(
        color: Color(0xFF019E35),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildBottomNavItemOval(
            "Dashboard",
            "assets/navbar/nav_dash.png",
            false,
            () => Navigator.pushReplacement(
              context,
              _animasiPindahHalaman(const HalamanDashboardAdmin()),
            ),
          ),
          _buildBottomNavItemOval(
            "Produk",
            "assets/navbar/nav_produk.png",
            false,
            () => Navigator.pushReplacement(
              context,
              _animasiPindahHalaman(const HalamanProdukAdmin()),
            ),
          ),
          _buildBottomNavItemOval(
            "Kasir",
            "assets/navbar/nav_kasir.png",
            true,
            () {},
          ),
          _buildBottomNavItemOval(
            "Laporan",
            "assets/navbar/nav_laporan.png",
            false,
            () => Navigator.pushReplacement(
              context,
              _animasiPindahHalaman(const HalamanLaporanAdmin()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavItemOval(
    String title,
    String iconPath,
    bool isActive,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              iconPath,
              height: isActive ? 20 : 18,
              color: isActive ? const Color(0xFF019E35) : Colors.white,
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: TextStyle(
                color: isActive ? const Color(0xFF019E35) : Colors.white,
                fontSize: 10,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
