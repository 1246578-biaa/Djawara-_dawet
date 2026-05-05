import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart'; // FIX: Import SharedPreferences
import '../get_started.dart';
import 'dashboard_admin.dart';
import 'kasir_admin.dart'; // FIX: Import Kasir
import 'laporan_admin.dart'; // FIX: Import Laporan
import 'tambah_produk.dart';
import 'edit_produk.dart';
import '../../config.dart';
import 'kelola_pengguna_admin.dart';

class HalamanProdukAdmin extends StatefulWidget {
  const HalamanProdukAdmin({super.key});

  @override
  State<HalamanProdukAdmin> createState() => _HalamanProdukAdminState();
}

class _HalamanProdukAdminState extends State<HalamanProdukAdmin> {
  String _kategoriAktif = "Semua";
  String _searchQuery = "";

  List _listProduk = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _ambilDataProduk();
  }

  Future<void> _ambilDataProduk() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/produk/get_produk.php"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            _listProduk = data['data'];
            _isLoading = false;
          });
        } else {
          _tampilkanError("Error Database: ${data['message']}");
        }
      }
    } catch (e) {
      print("Error ambil data: $e");
      _tampilkanError("Gagal terhubung ke Database. Cek IP & XAMPP!");
    }
  }

  void _tampilkanError(String pesan) {
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _hapusProduk(String id) async {
    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/produk/hapus_produk.php"),
        body: {"id": id},
      );
      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        _ambilDataProduk();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Produk & Gambar berhasil dihapus!",
              style: TextStyle(fontSize: 12),
            ),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Gagal Hapus: ${data['message']}",
              style: const TextStyle(fontSize: 12),
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      print("Error hapus data: $e");
    }
  }

  void _konfirmasiHapus(String id, String namaProduk) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          "Konfirmasi Hapus",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Text(
          "Apakah Anda yakin ingin menghapus produk '$namaProduk'?\n\nGambar produk juga akan terhapus dari server.",
          style: const TextStyle(fontSize: 14),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tidak", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _hapusProduk(id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              "Ya, Hapus",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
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
      backgroundColor: const Color(0xFFFFF1FA),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            _animasiPindahHalaman(const HalamanTambahProduk()),
          );
          _ambilDataProduk();
        },
        backgroundColor: const Color(0xFF019E35),
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),

      body: SafeArea(
        child: Column(
          children: [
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

            Container(
              color: const Color(0xFF025D20),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: const Text(
                "Kelola Produk",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Container(
              color: Colors.white,
              width: double.infinity,
              padding: const EdgeInsets.only(top: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildModernTab("Semua"),
                  _buildModernTab("Dawet"),
                  _buildModernTab("Ketan"),
                  _buildModernTab("Sitaroo"),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Container(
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 2,
                ),
                child: Row(
                  children: [
                    Image.asset(
                      "assets/navbar/icon_search.png",
                      height: 20,
                      color: const Color(0xFF019E35),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                        decoration: const InputDecoration(
                          hintText: "Cari produk di sini...",
                          hintStyle: TextStyle(
                            color: Colors.black38,
                            fontSize: 13,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF019E35),
                      ),
                    )
                  : _listProduk.isEmpty
                  ? const Center(
                      child: Text(
                        "Belum ada produk.",
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(
                        left: 20,
                        right: 20,
                        top: 10,
                        bottom: 100,
                      ),
                      itemCount: _listProduk.length,
                      itemBuilder: (context, index) {
                        var item = _listProduk[index];

                        bool matchKategori =
                            _kategoriAktif == "Semua" ||
                            item['kategori'].toString().toLowerCase() ==
                                _kategoriAktif.toLowerCase();
                        bool matchSearch = item['nama_produk']
                            .toString()
                            .toLowerCase()
                            .contains(_searchQuery.toLowerCase());

                        if (!matchKategori || !matchSearch)
                          return const SizedBox.shrink();

                        String namaGambar = item['gambar'].toString();
                        String imageUrl =
                            "${ApiConfig.baseUrl}/tampil_gambar.php?file=$namaGambar";

                        return Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 20,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  color: Colors.grey.shade200,
                                  child: Image.network(
                                    imageUrl,
                                    width: 64,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                              width: 64,
                                              height: 80,
                                              color: Colors.grey.shade300,
                                              child: const Icon(
                                                Icons.fastfood,
                                                color: Colors.grey,
                                                size: 30,
                                              ),
                                            ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      item['nama_produk'],
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item['kategori'].toString().toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      "Rp. ${double.parse(item['harga'].toString()).toInt()}",
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: const Color(0xFF019E35),
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.circular(5),
                                        color: Colors.white,
                                      ),
                                      child: Text(
                                        "Tersedia : ${item['stok']}",
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF025D20),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  InkWell(
                                    onTap: () async {
                                      bool? suksesUpdate =
                                          await Navigator.push<bool>(
                                            context,
                                            _animasiPindahHalaman<bool>(
                                              HalamanEditProduk(
                                                produkData: item,
                                              ),
                                            ),
                                          );
                                      if (suksesUpdate == true) {
                                        _ambilDataProduk();
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                        ),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Image.asset(
                                        "assets/navbar/icon_edit.png",
                                        height: 16,
                                        color: const Color(0xFF019E35),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  InkWell(
                                    onTap: () => _konfirmasiHapus(
                                      item['id'].toString(),
                                      item['nama_produk'].toString(),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                        ),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Image.asset(
                                        "assets/navbar/icon_delete.png",
                                        height: 16,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(top: 4, bottom: 4),
        decoration: const BoxDecoration(
          color: Color(0xFF019E35),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
              true,
              () {},
            ),
            _buildBottomNavItemOval(
              "Kasir",
              "assets/navbar/nav_kasir.png",
              false,
              () => Navigator.pushReplacement(
                context,
                _animasiPindahHalaman(const HalamanKasirAdmin()),
              ),
            ), // FIX: Tombol Kasir Aktif
            _buildBottomNavItemOval(
              "Laporan",
              "assets/navbar/nav_laporan.png",
              false,
              () => Navigator.pushReplacement(
                context,
                _animasiPindahHalaman(const HalamanLaporanAdmin()),
              ),
            ), // FIX: Tombol Laporan Aktif
          ],
        ),
      ),
    );
  }

  Widget _buildModernTab(String judul) {
    bool isAktif = _kategoriAktif == judul;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _kategoriAktif = judul),
        child: Container(
          color: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Column(
            children: [
              Text(
                judul,
                style: TextStyle(
                  color: isAktif ? const Color(0xFF019E35) : Colors.grey,
                  fontWeight: isAktif ? FontWeight.bold : FontWeight.normal,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 5),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 3,
                width: isAktif ? 40 : 0,
                decoration: BoxDecoration(
                  color: const Color(0xFF019E35),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ),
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
