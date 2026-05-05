import 'package:flutter/material.dart';
import '../../config.dart';
import 'pembayaran_cash.dart';
import 'pembayaran_qris.dart';

class HalamanCheckoutCustomer extends StatefulWidget {
  final List<Map<String, dynamic>> keranjang;
  final int totalHarga;
  const HalamanCheckoutCustomer({
    super.key,
    required this.keranjang,
    required this.totalHarga,
  });

  @override
  State<HalamanCheckoutCustomer> createState() =>
      _HalamanCheckoutCustomerState();
}

class _HalamanCheckoutCustomerState extends State<HalamanCheckoutCustomer> {
  String _metodeTerpilih = "CASH";
  final TextEditingController _pesanController = TextEditingController();

  // FIX: Menggunakan double.parse lalu toInt() agar kebal dari angka .00
  int get _subtotal => widget.keranjang.fold(0, (sum, item) {
    int harga = double.parse(item['harga'].toString()).toInt();
    return sum + (harga * (item['qty'] as int));
  });

  int get _totalBayar => _subtotal;

  String _formatRupiah(int nominal) {
    return nominal.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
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
    return Scaffold(
      backgroundColor: const Color(0xFFEBEBEB),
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
            "Checkout",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // List Pesanan dan Catatan
            _buildSectionContainer(
              child: Column(
                children: [
                  ...widget.keranjang
                      .map((item) => _buildItemRingkasan(item))
                      .toList(),
                  const SizedBox(height: 5),
                  TextField(
                    controller: _pesanController,
                    decoration: InputDecoration(
                      hintText: "Tambahkan Pesan Disini...",
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.black26),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFF019E35)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),

            // Metode Pembayaran
            _buildSectionContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Metode Pembayaran",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildPaymentButton("CASH"),
                      _buildPaymentButton("QRIS"),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),

            // Rincian Pembayaran
            _buildSectionContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Rincian Pembayaran",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 15),
                  _buildRowBiaya(
                    "Subtotal Pesanan",
                    "Rp. ${_formatRupiah(_subtotal)}",
                  ),
                  const Divider(
                    thickness: 1,
                    height: 25,
                    color: Colors.black12,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total pembayaran",
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        "Rp ${_formatRupiah(_totalBayar)}",
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // Tombol Lanjut Bayar
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  if (_metodeTerpilih == "CASH") {
                    Navigator.push(
                      context,
                      _animasiPindahHalaman(
                        HalamanPembayaranCash(
                          keranjang: widget.keranjang,
                          totalBayar: _totalBayar,
                          catatan: _pesanController.text,
                        ),
                      ),
                    );
                  } else {
                    Navigator.push(
                      context,
                      _animasiPindahHalaman(
                        HalamanPembayaranQris(
                          keranjang: widget.keranjang,
                          totalBayar: _totalBayar,
                          catatan: _pesanController.text,
                        ),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF019E35),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "Buat Pesanan",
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

  Widget _buildSectionContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: child,
    );
  }

  Widget _buildItemRingkasan(Map<String, dynamic> item) {
    String imageUrl =
        "${ApiConfig.baseUrl}/tampil_gambar.php?file=${item['gambar']}";
    // FIX: Parse harga dengan aman
    int hargaItem = double.parse(item['harga'].toString()).toInt();

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                imageUrl,
                width: 79,
                height: 101,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) =>
                    Container(width: 79, height: 101, color: Colors.grey),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['nama_produk'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Rp. ${_formatRupiah(hargaItem)}",
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        "${item['qty']} x",
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 25, color: Colors.black12),
      ],
    );
  }

  Widget _buildPaymentButton(String label) {
    bool isSelected = _metodeTerpilih == label;
    return GestureDetector(
      onTap: () => setState(() => _metodeTerpilih = label),
      child: Container(
        width: 120,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF019E35) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF019E35)),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF019E35),
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRowBiaya(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.black87, fontSize: 12),
          ),
          Text(
            nilai,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
