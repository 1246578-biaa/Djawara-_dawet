import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../config.dart';

class HalamanDetailPesananCustomer extends StatefulWidget {
  final Map<String, dynamic> dataPesanan;
  const HalamanDetailPesananCustomer({super.key, required this.dataPesanan});

  @override
  State<HalamanDetailPesananCustomer> createState() =>
      _HalamanDetailPesananCustomerState();
}

class _HalamanDetailPesananCustomerState
    extends State<HalamanDetailPesananCustomer> {
  List<dynamic> _detailItems = [];
  bool _isLoading = true;
  Map<String, dynamic> _infoLengkap =
      {}; // Untuk menampung info terbaru dari database

  @override
  void initState() {
    super.initState();
    _ambilDetailPesanan();
  }

  Future<void> _ambilDetailPesanan() async {
    try {
      String orderId = widget.dataPesanan['order_id'].toString();
      final response = await http.get(
        Uri.parse(
          "${ApiConfig.baseUrl}/pesanan/get_detail_riwayat.php?order_id=$orderId",
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            _detailItems = data['data'];
            // Simpan info pesanan terbaru dari API kalau ada
            if (data['info'] != null) {
              _infoLengkap = data['info'];
            }
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  String _formatRupiah(int nominal) {
    return nominal.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'selesai':
        return const Color(0xFF019E35);
      case 'diproses':
      case 'menunggu':
        return const Color(0xFFF57C00);
      case 'dibatalkan':
        return const Color(0xFFD32F2F);
      default:
        return const Color(0xFFF57C00);
    }
  }

  String _formatTanggal(String dateTimeStr) {
    try {
      DateTime dt = DateTime.parse(dateTimeStr);
      List<String> bulan = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Ags',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      String jam = dt.hour.toString().padLeft(2, '0');
      String menit = dt.minute.toString().padLeft(2, '0');
      return "${dt.day} ${bulan[dt.month - 1]} ${dt.year} . $jam.$menit";
    } catch (e) {
      return dateTimeStr;
    }
  }

  // ==========================================
  // FIX: FUNGSI LIHAT GAMBAR (HANYA MELIHAT)
  // ==========================================
  void _lihatBuktiQris(String namaFile) {
    String imageUrl = "${ApiConfig.baseUrl}/tampil_gambar.php?file=$namaFile";
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          "Bukti Transfer Anda",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (c, e, s) => Container(
                  padding: const EdgeInsets.all(20),
                  color: Colors.grey.shade100,
                  child: const Text(
                    "Gambar gagal dimuat atau belum tersedia.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Tutup",
                style: TextStyle(
                  color: Color(0xFF019E35),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ambil data terbaru dari API jika ada, jika tidak pakai data bawaan dari keranjang/riwayat
    String rawStatus =
        _infoLengkap['status_pesanan']?.toString() ??
        widget.dataPesanan['status_pesanan']?.toString() ??
        'diproses';
    if (rawStatus.isEmpty || rawStatus == "null") rawStatus = 'diproses';
    Color statusColor = _getStatusColor(rawStatus);
    String textStatus = rawStatus.toUpperCase();

    String noInvoice =
        "#INV-${widget.dataPesanan['order_id'].toString().padLeft(4, '0')}";
    String tglPesan = _infoLengkap['tanggal_pesan'] != null
        ? _formatTanggal(_infoLengkap['tanggal_pesan'])
        : _formatTanggal(widget.dataPesanan['tanggal_pesan']);

    int totalHarga =
        (double.tryParse(
                  _infoLengkap['total_harga']?.toString() ??
                      widget.dataPesanan['total_harga']?.toString() ??
                      "0",
                ) ??
                0)
            .toInt();

    String metodeBayar =
        _infoLengkap['metode_pembayaran']?.toString().toUpperCase() ??
        widget.dataPesanan['metode_pembayaran']?.toString().toUpperCase() ??
        "CASH";

    String catatan =
        _infoLengkap['catatan']?.toString() ??
        widget.dataPesanan['catatan']?.toString() ??
        "";
    if (catatan == "null") catatan = "";

    // Ambil bukti bayar
    String buktiBayar =
        _infoLengkap['bukti_bayar']?.toString() ??
        widget.dataPesanan['bukti_bayar']?.toString() ??
        "";
    if (buktiBayar == "null") buktiBayar = "";

    return Scaffold(
      backgroundColor: const Color(0xFFFFF1FA),
      body: SafeArea(
        child: Column(
          children: [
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
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 5),
                  const Text(
                    "Detail Pesanan",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF019E35),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "Status Pesanan",
                                      style: TextStyle(
                                        color: Colors.black54,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        textStatus,
                                        style: TextStyle(
                                          color: statusColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(
                                  height: 30,
                                  color: Colors.black12,
                                ),
                                const Text(
                                  "Nomor Invoice",
                                  style: TextStyle(
                                    color: Colors.black54,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  noInvoice,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                const Text(
                                  "Tanggal Pesanan",
                                  style: TextStyle(
                                    color: Colors.black54,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  tglPesan,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                ),

                                const SizedBox(height: 15),
                                const Text(
                                  "Metode Pembayaran",
                                  style: TextStyle(
                                    color: Colors.black54,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  metodeBayar,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Color(0xFF019E35),
                                  ),
                                ),

                                // ==========================================
                                // TOMBOL LIHAT BUKTI QRIS SAJA
                                // ==========================================
                                if (metodeBayar.contains('QRIS')) ...[
                                  const SizedBox(height: 10),
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        _lihatBuktiQris(buktiBayar),
                                    icon: const Icon(
                                      Icons.receipt_long,
                                      size: 16,
                                      color: Color(0xFF019E35),
                                    ),
                                    label: const Text(
                                      "Lihat Bukti Transfer",
                                      style: TextStyle(
                                        color: Color(0xFF019E35),
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: Color(0xFF019E35),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ),
                                ],

                                if (catatan.isNotEmpty) ...[
                                  const SizedBox(height: 15),
                                  const Text(
                                    "Catatan Pesanan",
                                    style: TextStyle(
                                      color: Colors.black54,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.black12),
                                    ),
                                    child: Text(
                                      catatan,
                                      style: const TextStyle(
                                        fontStyle: FontStyle.italic,
                                        fontSize: 12,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 15),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Rincian Pesanan",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 15),
                                ..._detailItems.map((item) {
                                  String imgUrl =
                                      "${ApiConfig.baseUrl}/tampil_gambar.php?file=${item['gambar']}";
                                  int hrg =
                                      (double.tryParse(
                                                item['harga']?.toString() ??
                                                    "0",
                                              ) ??
                                              0)
                                          .toInt();
                                  int qty =
                                      (double.tryParse(
                                                item['qty']?.toString() ?? "1",
                                              ) ??
                                              1)
                                          .toInt();

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 15),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: Image.network(
                                            imgUrl,
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                            errorBuilder: (c, e, s) =>
                                                Container(
                                                  width: 60,
                                                  height: 60,
                                                  color: Colors.grey.shade200,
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
                                                item['nama_produk']
                                                        ?.toString() ??
                                                    'Produk',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                "$qty x Rp ${_formatRupiah(hrg)}",
                                                style: const TextStyle(
                                                  color: Colors.black54,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          "Rp ${_formatRupiah(hrg * qty)}",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),

                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 5),
                                  child: Text(
                                    "--------------------------------------------------",
                                    maxLines: 1,
                                    overflow: TextOverflow.clip,
                                    style: TextStyle(color: Colors.black26),
                                  ),
                                ),

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "Total Pembayaran",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    Text(
                                      "Rp ${_formatRupiah(totalHarga)}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 16,
                                        color: Color(0xFF019E35),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
