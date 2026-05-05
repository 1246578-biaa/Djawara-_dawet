import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config.dart';
import '../get_started.dart';
import 'beranda.dart';
import 'menu_customer.dart';
import 'riwayat_customer.dart';
import 'edit_profil_customer.dart';
import 'ubah_password_customer.dart';

class HalamanProfilCustomer extends StatefulWidget {
  const HalamanProfilCustomer({super.key});

  @override
  State<HalamanProfilCustomer> createState() => _HalamanProfilCustomerState();
}

class _HalamanProfilCustomerState extends State<HalamanProfilCustomer> {
  Map<String, dynamic>? _dataUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _ambilDataProfil();
  }

  Future<void> _ambilDataProfil() async {
    setState(() => _isLoading = true);
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String idUser = prefs.getString('id_user') ?? "0";

      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/user/get_profil.php?id=$idUser"),
      );
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['status'] == 'success') {
          setState(() {
            _dataUser = result['data'];
            _isLoading = false;
          });
        } else {
          setState(() => _isLoading = false);
        }
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _prosesLogout() async {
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
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 400),
    );
  }

  @override
  Widget build(BuildContext context) {
    String namaLengkap = _dataUser != null
        ? (_dataUser!['nama_lengkap'] ?? "-")
        : "-";
    String username = _dataUser != null ? (_dataUser!['username'] ?? "-") : "-";
    String noWa = _dataUser != null ? (_dataUser!['no_wa'] ?? "-") : "-";
    String pathAvatar =
        _dataUser?['avatar'] ?? 'assets/avatar/avatar_default.png';

    return Scaffold(
      // Latar belakang sedikit off-white agar kartu putihnya menonjol
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF019E35)),
              )
            : Column(
                children: [
                  // ==========================================
                  // HEADER MODERN GRADASI
                  // ==========================================
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF025D20), Color(0xFF019E35)],
                      ),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(40),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.only(
                      top: 15,
                      left: 25,
                      right: 25,
                      bottom: 35,
                    ),
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: Image.asset(
                            "assets/global/logo_putih.png",
                            height: 40,
                            fit: BoxFit.contain,
                            errorBuilder: (c, e, s) =>
                                const SizedBox(height: 40),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // FOTO PROFIL DENGAN SHADOW
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 48,
                            backgroundColor: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Image.asset(
                                pathAvatar,
                                errorBuilder: (c, e, s) => const Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Color(0xFF019E35),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          namaLengkap,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            username == "-" ? "@-" : "@$username",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ==========================================
                  // KONTEN PROFIL MODERN (FLOATING CARDS)
                  // ==========================================
                  Expanded(
                    child: RefreshIndicator(
                      color: const Color(0xFF019E35),
                      onRefresh: _ambilDataProfil,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 25,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(left: 5, bottom: 12),
                              child: Text(
                                "Informasi Pribadi",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Color(0xFF025D20),
                                ),
                              ),
                            ),

                            // KARTU INFO PRIBADI
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 15,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  _buildInfoTile(
                                    Icons.person_rounded,
                                    "Nama Lengkap",
                                    namaLengkap,
                                  ),
                                  const Divider(
                                    height: 1,
                                    color: Color(0xFFF0F0F0),
                                    indent: 65,
                                    endIndent: 20,
                                  ),
                                  _buildInfoTile(
                                    Icons.phone_android_rounded,
                                    "Nomor WhatsApp",
                                    noWa,
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 30),
                            const Padding(
                              padding: EdgeInsets.only(left: 5, bottom: 12),
                              child: Text(
                                "Pengaturan Akun",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Color(0xFF025D20),
                                ),
                              ),
                            ),

                            // KARTU PENGATURAN SESI
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 15,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  _buildActionTile(
                                    Icons.edit_rounded,
                                    "Edit Profil",
                                    () async {
                                      if (_dataUser != null &&
                                          _dataUser!['id'] != null) {
                                        bool? isUpdated = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                HalamanEditProfilCustomer(
                                                  dataUser: _dataUser!,
                                                ),
                                          ),
                                        );
                                        if (isUpdated == true)
                                          _ambilDataProfil();
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Silakan login ulang!",
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                  const Divider(
                                    height: 1,
                                    color: Color(0xFFF0F0F0),
                                    indent: 65,
                                    endIndent: 20,
                                  ),
                                  _buildActionTile(
                                    Icons.lock_rounded,
                                    "Ubah Password",
                                    () {
                                      if (_dataUser != null &&
                                          _dataUser!['id'] != null) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                HalamanUbahPasswordCustomer(
                                                  dataUser: _dataUser!,
                                                ),
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Silakan login ulang!",
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 40),

                            // TOMBOL LOGOUT SOFT-DANGER
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton.icon(
                                onPressed: _prosesLogout,
                                icon: const Icon(
                                  Icons.logout_rounded,
                                  color: Color(0xFFD32F2F),
                                  size: 20,
                                ),
                                label: const Text(
                                  "Keluar Akun",
                                  style: TextStyle(
                                    color: Color(0xFFD32F2F),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(
                                    0xFFFFF0F0,
                                  ), // Merah sangat pudar
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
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

  // WIDGET BARU: INFO TILE LEBIH BERSIH
  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF019E35).withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF019E35), size: 22),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.black45,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET BARU: ACTION TILE LEBIH MINIMALIS
  Widget _buildActionTile(IconData icon, String title, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF025D20), size: 22),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.black26,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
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
          _buildNavItem(
            "Beranda",
            "assets/navbar/nav_dash.png",
            false,
            () => Navigator.pushReplacement(
              context,
              _animasiPindahHalaman(const HalamanBeranda()),
            ),
          ),
          _buildNavItem(
            "Menu",
            "assets/navbar/nav_produk.png",
            false,
            () => Navigator.pushReplacement(
              context,
              _animasiPindahHalaman(const HalamanMenuCustomer()),
            ),
          ),
          _buildNavItem(
            "Riwayat",
            "assets/navbar/nav_riwayat.png",
            false,
            () => Navigator.pushReplacement(
              context,
              _animasiPindahHalaman(const HalamanRiwayatPesananCustomer()),
            ),
          ),
          _buildNavItem("Profil", "assets/navbar/nav_profil.png", true, () {}),
        ],
      ),
    );
  }

  Widget _buildNavItem(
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
