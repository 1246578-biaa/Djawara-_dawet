import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config.dart';

// Import halaman untuk navigasi Popup Menu
import '../get_started.dart';
import 'kelola_pengguna_admin.dart';

class HalamanEditProduk extends StatefulWidget {
  final Map
  produkData; // Menerima data produk yang mau diedit dari halaman sebelumnya

  const HalamanEditProduk({super.key, required this.produkData});

  @override
  State<HalamanEditProduk> createState() => _HalamanEditProdukState();
}

class _HalamanEditProdukState extends State<HalamanEditProduk> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _hargaController = TextEditingController();
  final TextEditingController _stokController = TextEditingController();

  String? _jenisTerpilih;
  final List<String> _kategoriList = ["Dawet", "Ketan", "Sitaroo"];

  XFile? _imageFileBaru; // Untuk nyimpan gambar baru kalau admin mau ganti
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    // OTOMATIS ISI FORM DENGAN DATA LAMA SAAT HALAMAN DIBUKA
    _namaController.text = widget.produkData['nama_produk'].toString();
    // Hilangkan koma desimal agar rapi
    _hargaController.text = double.parse(
      widget.produkData['harga'].toString(),
    ).toInt().toString();
    _stokController.text = widget.produkData['stok'].toString();

    // Sesuaikan format huruf kategori (huruf besar di awal) agar cocok dengan Dropdown
    String kat = widget.produkData['kategori'].toString().toLowerCase();
    if (kat == 'dawet') {
      _jenisTerpilih = "Dawet";
    } else if (kat == 'ketan') {
      _jenisTerpilih = "Ketan";
    } else if (kat == 'sitaroo') {
      _jenisTerpilih = "Sitaroo";
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() {
        _imageFileBaru = pickedFile;
      });
    }
  }

  Future<void> _simpanPerubahan() async {
    if (_namaController.text.isEmpty ||
        _hargaController.text.isEmpty ||
        _stokController.text.isEmpty ||
        _jenisTerpilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Harap isi semua data!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      var uri = Uri.parse("${ApiConfig.baseUrl}/produk/edit_produk.php");
      var request = http.MultipartRequest("POST", uri);

      // Kirim ID produk yang mau diedit
      request.fields['id'] = widget.produkData['id'].toString();
      request.fields['nama_produk'] = _namaController.text;
      request.fields['harga'] = _hargaController.text;
      request.fields['stok'] = _stokController.text;
      request.fields['kategori'] = _jenisTerpilih!.toLowerCase();

      // Kalau pilih gambar baru, kirim gambarnya. Kalau nggak, abaikan.
      if (_imageFileBaru != null) {
        var pic = await http.MultipartFile.fromBytes(
          "gambar",
          await _imageFileBaru!.readAsBytes(),
          filename: _imageFileBaru!.name,
        );
        request.files.add(pic);
      }

      var response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final jsonResponse = jsonDecode(responseData);

        if (jsonResponse['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Berhasil Update Produk!"),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Gagal: ${jsonResponse['message']}"),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Error Koneksi Server"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print("Error Upload: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isUploading = false);
    }
  }

  // Fungsi Logout untuk Popup Menu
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

  Widget _buildModernInput({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType type = TextInputType.text,
    String? prefix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: Color(0xFF025D20),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: type,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: const Color(0xFF019E35), size: 20),
              prefixText: prefix,
              prefixStyle: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 14,
                horizontal: 16,
              ),
              isDense: true,
              hintText: "Masukkan $label...",
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Siapkan URL gambar lama
    String namaGambarLama = widget.produkData['gambar'].toString();
    String urlGambarLama =
        "${ApiConfig.baseUrl}/tampil_gambar.php?file=$namaGambarLama";

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            // =========================================================
            // MASTER HEADER (SAMA DENGAN HALAMAN PRODUK)
            // =========================================================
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
                  // POPUP MENU PROFIL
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

            // SUB-HEADER
            Container(
              color: const Color(0xFF025D20),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 15),
                  const Text(
                    "Edit Produk",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // =========================================================
                      // AREA UPLOAD FOTO DIPERBESAR & DISESUAIKAN GAMBAR
                      // =========================================================
                      const Text(
                        "Foto Produk",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Color(0xFF025D20),
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          width: double.infinity,
                          height: 200, // Diperbesar menyesuaikan halaman tambah
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFF2FCF5,
                            ), // Background hijau super muda
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: const Color(
                                0xFFA6E2B3,
                              ), // Border hijau muda
                              width: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: _imageFileBaru != null
                                ? (kIsWeb
                                      ? Image.network(
                                          _imageFileBaru!.path,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                        )
                                      : Image.file(
                                          File(_imageFileBaru!.path),
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                        ))
                                : Image.network(
                                    urlGambarLama,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    errorBuilder: (c, e, s) => Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(15),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(
                                                  0.05,
                                                ),
                                                blurRadius: 5,
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.add_a_photo_rounded,
                                            size: 35,
                                            color: Color(0xFF019E35),
                                          ),
                                        ),
                                        const SizedBox(height: 15),
                                        const Text(
                                          "Tap untuk ubah foto",
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF019E35),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        const Text(
                                          "Format: JPG/PNG (Max 2MB)",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      _buildModernInput(
                        label: "Nama Produk",
                        controller: _namaController,
                        icon: Icons.fastfood_rounded,
                      ),
                      _buildModernInput(
                        label: "Harga Jual",
                        controller: _hargaController,
                        icon: Icons.attach_money_rounded,
                        type: TextInputType.number,
                        prefix: "Rp ",
                      ),
                      _buildModernInput(
                        label: "Stok Tersedia",
                        controller: _stokController,
                        icon: Icons.inventory_2_rounded,
                        type: TextInputType.number,
                      ),

                      const Text(
                        "Kategori Produk",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Color(0xFF025D20),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: DropdownButtonFormField<String>(
                          value: _jenisTerpilih,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFF019E35),
                          ),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.category_rounded,
                              color: Color(0xFF019E35),
                              size: 20,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 16,
                            ),
                            isDense: true,
                          ),
                          hint: Text(
                            "Pilih kategori...",
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 13,
                            ),
                          ),
                          items: _kategoriList
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(
                                    e,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _jenisTerpilih = v),
                        ),
                      ),

                      const SizedBox(height: 35),

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isUploading ? null : _simpanPerubahan,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF019E35),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 5,
                            shadowColor: const Color(
                              0xFF019E35,
                            ).withOpacity(0.5),
                          ),
                          child: _isUploading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  "Simpan Perubahan",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
