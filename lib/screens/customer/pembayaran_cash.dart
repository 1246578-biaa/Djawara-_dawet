import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart'; // FIX: Tambahan untuk sesi
import '../../config.dart';
import 'menu_customer.dart';

class HalamanPembayaranCash extends StatefulWidget {
  final List<Map<String, dynamic>> keranjang;
  final int totalBayar;
  final String catatan;

  const HalamanPembayaranCash({
    super.key,
    required this.keranjang,
    required this.totalBayar,
    required this.catatan,
  });

  @override
  State<HalamanPembayaranCash> createState() => _HalamanPembayaranCashState();
}

class _HalamanPembayaranCashState extends State<HalamanPembayaranCash> {
  bool _isLoading = false;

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

    // Otomatis kembali ke Menu setelah 4 Detik
    Future.delayed(const Duration(milliseconds: 4000), () {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HalamanMenuCustomer()),
        (route) => false,
      );
    });
  }

  Future<void> _prosesBayar() async {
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
      request.fields['metode'] = 'cash';
      request.fields['total_harga'] = widget.totalBayar.toString();
      request.fields['items'] = jsonEncode(widget.keranjang);

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      print("RESPONSE DB: $responseBody");

      if (response.statusCode == 200) {
        _tampilkanPopupSukses();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal Simpan (Kode: ${response.statusCode})"),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Koneksi Error")));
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
            "Cash",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              "assets/pembayaran/icon_cash.png",
              height: 120,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.payments_outlined,
                size: 100,
                color: Color(0xFF019E35),
              ),
            ),
            const SizedBox(height: 25),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFF019E35).withOpacity(0.4),
                  width: 1.2,
                ),
              ),
              child: Column(
                children: const [
                  Text(
                    "YUK BAYAR!",
                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                  ),
                  SizedBox(height: 15),
                  Text(
                    "Siapkan uang anda, silahkan menuju ke area kasir untuk melakukan pembayaran offline pesananmu.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _prosesBayar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF019E35),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Bayar Di Kasir",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
