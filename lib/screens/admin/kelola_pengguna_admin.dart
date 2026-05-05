import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../config.dart';

class HalamanKelolaPenggunaAdmin extends StatefulWidget {
  const HalamanKelolaPenggunaAdmin({super.key});

  @override
  State<HalamanKelolaPenggunaAdmin> createState() =>
      _HalamanKelolaPenggunaAdminState();
}

class _HalamanKelolaPenggunaAdminState
    extends State<HalamanKelolaPenggunaAdmin> {
  List<dynamic> _listPengguna = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _ambilDataPengguna();
  }

  Future<void> _ambilDataPengguna() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/user/get_pengguna.php"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            _listPengguna = data['data'];
            _isLoading = false;
          });
        } else {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal memuat data pengguna")),
      );
    }
  }

  Future<void> _hapusPengguna(String idUser, String nama) async {
    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/user/hapus_pengguna.php"),
        body: {'id_user': idUser},
      );

      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Akun $nama beserta pesanannya berhasil dihapus"),
            backgroundColor: const Color(0xFF019E35),
          ),
        );
        _ambilDataPengguna(); // Refresh data
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message']), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Terjadi kesalahan jaringan"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _konfirmasiHapus(String id, String nama) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          "Konfirmasi Hapus",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: Text(
          "Apakah kamu yakin ingin menghapus akun '$nama'?\n\nPERINGATAN: Semua riwayat pesanan milik pengguna ini juga akan dihapus permanen!",
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _hapusPengguna(id, nama);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              "Ya, Hapus",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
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
            // ==========================================
            // HEADER HIJAU TUA (Mirip Detail Pesanan)
            // ==========================================
            Container(
              color: const Color(0xFF025D20),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: () =>
                        Navigator.pop(context), // Tombol kembali ke Dashboard
                  ),
                  const SizedBox(width: 5),
                  const Text(
                    "Kelola Pengguna",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // KONTEN DAFTAR PENGGUNA
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF019E35),
                      ),
                    )
                  : _listPengguna.isEmpty
                  ? const Center(
                      child: Text(
                        "Tidak ada data customer",
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : RefreshIndicator(
                      color: const Color(0xFF019E35),
                      onRefresh: _ambilDataPengguna,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 20,
                        ),
                        itemCount: _listPengguna.length,
                        itemBuilder: (context, index) {
                          var user = _listPengguna[index];
                          String pathAvatar =
                              user['avatar'] ??
                              'assets/avatar/avatar_default.png';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            padding: const EdgeInsets.all(15),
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
                            child: Row(
                              children: [
                                // FOTO PROFIL BULAT
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.grey.shade200,
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 28,
                                    backgroundColor: Colors.white,
                                    child: Padding(
                                      padding: const EdgeInsets.all(4.0),
                                      child: Image.asset(
                                        pathAvatar,
                                        errorBuilder: (c, e, s) => const Icon(
                                          Icons.person,
                                          size: 35,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user['nama_lengkap'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "@${user['username']}",
                                        style: const TextStyle(
                                          color: Color(0xFF019E35),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        user['no_wa'].toString().isEmpty ||
                                                user['no_wa'] == "null"
                                            ? "Tanpa WA"
                                            : "WA: ${user['no_wa']}",
                                        style: const TextStyle(
                                          color: Colors.black54,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // ==========================================
                                // FIX: CUSTOM ICON DELETE
                                // ==========================================
                                IconButton(
                                  icon: Image.asset(
                                    "assets/navbar/icon_delete.png",
                                    height: 22,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => _konfirmasiHapus(
                                    user['id'].toString(),
                                    user['nama_lengkap'],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
      // NAVBAR BOTTOM DIHAPUS 100%
    );
  }
}
