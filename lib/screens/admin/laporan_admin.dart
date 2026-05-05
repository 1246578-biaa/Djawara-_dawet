import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config.dart';
import '../get_started.dart';
import 'dashboard_admin.dart';
import 'produk_admin.dart';
import 'kasir_admin.dart';
import 'kelola_pengguna_admin.dart';

class HalamanLaporanAdmin extends StatefulWidget {
  const HalamanLaporanAdmin({super.key});

  @override
  State<HalamanLaporanAdmin> createState() => _HalamanLaporanAdminState();
}

class _HalamanLaporanAdminState extends State<HalamanLaporanAdmin> {
  bool _isLoading = true;
  String _tahun = "2026";
  int _totDawet = 0;
  int _totKetan = 0;
  int _totSitaroo = 0;
  List _rekapBulanan = [];

  final List<String> _namaBulan = [
    "Januari",
    "Februari",
    "Maret",
    "April",
    "Mei",
    "Juni",
    "Juli",
    "Agustus",
    "September",
    "Oktober",
    "November",
    "Desember",
  ];

  @override
  void initState() {
    super.initState();
    _ambilDataLaporan();
  }

  Future<void> _ambilDataLaporan() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/laporan/get_laporan.php"),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            _tahun = data['tahun'].toString();
            _totDawet = int.tryParse(data['total']['dawet'].toString()) ?? 0;
            _totKetan = int.tryParse(data['total']['ketan'].toString()) ?? 0;
            _totSitaroo =
                int.tryParse(data['total']['sitaroo'].toString()) ?? 0;
            _rekapBulanan = data['rekap_bulanan'] ?? [];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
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

  // WIDGET KARTU TOTAL
  Widget _buildKartuTotal(
    String judul,
    int total,
    Color bgColor,
    Color textColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            judul,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            total.toString(),
            style: TextStyle(
              color: textColor,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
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
                "Laporan Penjualan",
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
                      onRefresh: _ambilDataLaporan,
                      color: const Color(0xFF019E35),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          vertical: 20,
                          horizontal: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // FILTER TANGGAL
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 15,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.calendar_today,
                                    size: 18,
                                    color: Colors.black54,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "01 Jan $_tahun",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 15,
                                    ),
                                    child: Text(
                                      "-",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.calendar_today,
                                    size: 18,
                                    color: Colors.black54,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "31 Des $_tahun",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 25),

                            // KARTU TOTAL 3 KATEGORI
                            Row(
                              children: [
                                Expanded(
                                  child: _buildKartuTotal(
                                    "Total Dawet",
                                    _totDawet,
                                    const Color(0xFFE8F5E9),
                                    const Color(0xFF019E35),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildKartuTotal(
                                    "Total Ketan",
                                    _totKetan,
                                    const Color(0xFFE8F5E9),
                                    const Color(0xFF019E35),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildKartuTotal(
                                    "Total Sitaroo",
                                    _totSitaroo,
                                    const Color(0xFFE8F5E9),
                                    const Color(0xFF019E35),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 30),

                            // TABEL REKAP BULANAN
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.black12),
                              ),
                              child: Text(
                                "Ringkasan penjualan tahun $_tahun",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),

                            // ==========================================
                            // FIX: TABEL RESPONSIVE (MENGISI PENUH CONTAINER)
                            // ==========================================
                            Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  return SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minWidth: constraints.maxWidth,
                                      ),
                                      child: DataTable(
                                        headingRowColor:
                                            MaterialStateProperty.all(
                                              const Color(0xFFD7E7BA),
                                            ),
                                        columnSpacing:
                                            25, // Diperkecil biar pas di HP
                                        horizontalMargin:
                                            15, // Margin pinggir diperkecil
                                        columns: const [
                                          DataColumn(
                                            label: Text(
                                              "Bulan",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Text(
                                              "Dawet",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Text(
                                              "Ketan",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Text(
                                              "Sitaroo",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        ],
                                        rows: _rekapBulanan.map((row) {
                                          int indexBulan =
                                              int.tryParse(
                                                row['bulan'].toString(),
                                              ) ??
                                              1;
                                          String namaBln =
                                              _namaBulan[indexBulan - 1];
                                          return DataRow(
                                            cells: [
                                              DataCell(
                                                Text(
                                                  namaBln,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ),
                                              DataCell(
                                                Center(
                                                  child: Text(
                                                    row['dawet'].toString(),
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              DataCell(
                                                Center(
                                                  child: Text(
                                                    row['ketan'].toString(),
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              DataCell(
                                                Center(
                                                  child: Text(
                                                    row['sitaroo'].toString(),
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 30),

                            // TOMBOL EKSPOR KE PDF
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final Uri url = Uri.parse(
                                    "${ApiConfig.baseUrl}/laporan/export_pdf.php",
                                  );
                                  if (!await launchUrl(
                                    url,
                                    mode: LaunchMode.externalApplication,
                                  )) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          "Gagal membuka browser untuk download PDF",
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(
                                  Icons.picture_as_pdf,
                                  color: Colors.black54,
                                ),
                                label: const Text(
                                  "Ekspor Laporan ke PDF",
                                  style: TextStyle(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.black26),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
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

  // NAVBAR BOTTOM STANDAR ADMIN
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
            false,
            () => Navigator.pushReplacement(
              context,
              _animasiPindahHalaman(const HalamanKasirAdmin()),
            ),
          ),
          _buildBottomNavItemOval(
            "Laporan",
            "assets/navbar/nav_laporan.png",
            true,
            () {},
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
