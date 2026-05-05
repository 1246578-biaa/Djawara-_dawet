import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart'; // FIX: Tambahan untuk sesi
import '../../config.dart';
import 'menu_customer.dart';

class HalamanPembayaranQris extends StatefulWidget {
  final List<Map<String, dynamic>> keranjang;
  final int totalBayar;
  final String catatan;

  const HalamanPembayaranQris({
    super.key,
    required this.keranjang,
    required this.totalBayar,
    required this.catatan,
  });

  @override
  State<HalamanPembayaranQris> createState() => _HalamanPembayaranQrisState();
}

class _HalamanPembayaranQrisState extends State<HalamanPembayaranQris> {
  XFile? _buktiPembayaran;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  Future<void> _uploadBukti() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _buktiPembayaran = image);
    }
  }

  void _tampilkanPopupSukses() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF019E35),
                      width: 3,
                    ),
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Color(0xFF019E35),
                    size: 60,
                  ),
                ),
                const SizedBox(height: 25),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF019E35)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: const [
                      Text(
                        "TERIMA KASIH !",
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Permintaan pesanan anda telah terkirim,\ntunggu konfirmasi dari kasir.\nPantau pesanan anda di halaman riwayat.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    Future.delayed(const Duration(milliseconds: 4000), () {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HalamanMenuCustomer()),
        (route) => false,
      );
    });
  }

  Future<void> _prosesSelesai() async {
    if (_buktiPembayaran == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Harap upload bukti pembayaran dahulu!"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      // ==========================================
      // FIX: Menarik ID User dari SharedPreferences
      // ==========================================
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String idUser = prefs.getString('id_user') ?? "0";

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/pesanan/buat_pesanan.php'),
      );

      // MENGGUNAKAN DATA SESUAI TABEL 'orders'
      request.fields['user_id'] = idUser; // ID Akun yang sedang Login
      request.fields['catatan'] = widget.catatan;
      request.fields['metode'] = 'qris';
      request.fields['total_harga'] = widget.totalBayar.toString();
      request.fields['items'] = jsonEncode(widget.keranjang);

      // Kirim Bukti Gambar
      request.files.add(
        http.MultipartFile.fromBytes(
          'bukti_bayar',
          await _buktiPembayaran!.readAsBytes(),
          filename: _buktiPembayaran!.name,
        ),
      );

      var response = await request.send();
      if (response.statusCode == 200) {
        _tampilkanPopupSukses();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Gagal Database")));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          backgroundColor: const Color(0xFF019E35),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 22,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            "QRIS",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          children: [
            // LOGO QRIS GPN ASSETS
            Image.asset(
              "assets/pembayaran/logo_qris_gpn.png",
              height: 45,
              errorBuilder: (c, e, s) => const Text(
                "QRIS | GPN",
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "DJAWARA DAWET",
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 15,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              "NMID: IDI2675698043",
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 4),
            const Text(
              "A01",
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 20),

            // KOTAK QR CODE ASSETS
            Container(
              width: 260,
              height: 260,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF019E35), width: 2.5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _buktiPembayaran != null
                    ? (kIsWeb
                          ? Image.network(
                              _buktiPembayaran!.path,
                              fit: BoxFit.cover,
                            )
                          : Image.file(
                              File(_buktiPembayaran!.path),
                              fit: BoxFit.cover,
                            ))
                    : Image.asset(
                        "assets/pembayaran/barcode_qris.png",
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.qr_code_2,
                              size: 150,
                              color: Colors.black87,
                            ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "SATU QRIS UNTUK SEMUA",
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 12,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "cek aplikasi penyelenggara\ndi: www.aspi-qris.id",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: Colors.black54,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 30),

            // FOOTER INFO CETAK
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Dicetak oleh: 93600914",
                      style: TextStyle(fontSize: 10, color: Colors.black54),
                    ),
                    Text(
                      "Versi Cetak: V1.0.2025.05.19",
                      style: TextStyle(fontSize: 10, color: Colors.black54),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _uploadBukti,
                    icon: Icon(
                      _buktiPembayaran != null
                          ? Icons.check_circle
                          : Icons.post_add,
                      color: const Color(0xFF019E35),
                      size: 20,
                    ),
                    label: Text(
                      _buktiPembayaran != null ? "Bukti Siap" : "Upload Bukti",
                      style: const TextStyle(
                        color: Color(0xFF019E35),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: const BorderSide(
                        color: Color(0xFF019E35),
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _prosesSelesai,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      backgroundColor: const Color(0xFF019E35),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            "Selesai",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
