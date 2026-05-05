import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../config.dart';

class HalamanDetailKasirAdmin extends StatefulWidget {
  final Map<String, dynamic> dataPesanan;
  const HalamanDetailKasirAdmin({super.key, required this.dataPesanan});

  @override
  State<HalamanDetailKasirAdmin> createState() =>
      _HalamanDetailKasirAdminState();
}

class _HalamanDetailKasirAdminState extends State<HalamanDetailKasirAdmin> {
  bool _isLoadingProses = false;
  bool _isLoadingData = true;

  List _detailItems = [];
  Map<String, dynamic> _infoLengkap = {};

  @override
  void initState() {
    super.initState();
    _ambilDetailPesanan();
  }

  Future<void> _ambilDetailPesanan() async {
    setState(() => _isLoadingData = true);
    try {
      String orderId = widget.dataPesanan['id'].toString();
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
            _infoLengkap = data['info'] ?? widget.dataPesanan;
            _isLoadingData = false;
          });
        }
      }
    } catch (e) {
      setState(() => _isLoadingData = false);
    }
  }

  String _formatRupiah(int nominal) {
    return nominal.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  String _formatTanggalLengkap(String dateTimeStr) {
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase().trim()) {
      case 'selesai':
        return const Color(0xFF019E35); // Hijau
      case 'dibatalkan':
        return const Color(0xFFD32F2F); // Merah
      case 'diproses':
      case 'menunggu':
      default:
        return const Color(0xFFF57C00); // Orange
    }
  }

  Future<void> _prosesAksi(String aksi, String pesanSukses) async {
    setState(() => _isLoadingProses = true);
    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/pesanan/update_status.php"),
        body: {'order_id': widget.dataPesanan['id'].toString(), 'action': aksi},
      );

      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(pesanSukses),
            backgroundColor: const Color(0xFF019E35),
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message']), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Gagal memproses, cek koneksi"),
          backgroundColor: Colors.red,
        ),
      );
    }
    setState(() => _isLoadingProses = false);
  }

  void _konfirmasiBatal() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          "Batalkan Pesanan?",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: const Text(
          "Stok produk akan dikembalikan secara otomatis. Lanjutkan?",
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tutup", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _prosesAksi(
                'dibatalkan',
                'Pesanan Dibatalkan! Stok telah dikembalikan.',
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              "Ya, Batalkan",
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

  // ==========================================
  // FIX FINAL: KEMBALI PAKAI TAMPIL_GAMBAR.PHP
  // ==========================================
  void _lihatBuktiQris(String namaFile) {
    String imageUrl = "${ApiConfig.baseUrl}/tampil_gambar.php?file=$namaFile";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text(
          "Bukti Transfer QRIS",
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
                errorBuilder: (context, error, stackTrace) => Container(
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
    String idOrder = widget.dataPesanan['id'].toString();
    String nama =
        _infoLengkap['nama_customer'] ??
        widget.dataPesanan['nama_customer']?.toString() ??
        'Customer';

    int totalHarga =
        (double.tryParse(
                  _infoLengkap['total_harga']?.toString() ??
                      widget.dataPesanan['total']?.toString() ??
                      widget.dataPesanan['total_harga']?.toString() ??
                      "0",
                ) ??
                0)
            .toInt();

    String metode =
        _infoLengkap['metode_pembayaran']?.toString().toUpperCase() ??
        widget.dataPesanan['metode']?.toString().toUpperCase() ??
        'CASH';

    String buktiBayar =
        _infoLengkap['bukti_bayar']?.toString() ??
        widget.dataPesanan['bukti_bayar']?.toString() ??
        "";
    if (buktiBayar == "null") buktiBayar = "";

    String noInvoice = "#INV-${idOrder.padLeft(4, '0')}";
    String rawTanggal = _infoLengkap['tanggal_pesan']?.toString() ?? "";
    String tanggalTampil = rawTanggal.isNotEmpty
        ? _formatTanggalLengkap(rawTanggal)
        : widget.dataPesanan['waktu']?.toString() ?? '-';

    String textStatus = "DIPROSES";

    if (_infoLengkap['status_pesanan'] != null &&
        _infoLengkap['status_pesanan'].toString().trim().isNotEmpty &&
        _infoLengkap['status_pesanan'].toString().trim().toLowerCase() !=
            "null") {
      textStatus = _infoLengkap['status_pesanan']
          .toString()
          .trim()
          .toUpperCase();
    } else if (widget.dataPesanan['status_pesanan'] != null &&
        widget.dataPesanan['status_pesanan'].toString().trim().isNotEmpty &&
        widget.dataPesanan['status_pesanan'].toString().trim().toLowerCase() !=
            "null") {
      textStatus = widget.dataPesanan['status_pesanan']
          .toString()
          .trim()
          .toUpperCase();
    } else if (widget.dataPesanan['status'] != null &&
        widget.dataPesanan['status'].toString().trim().isNotEmpty &&
        widget.dataPesanan['status'].toString().trim().toLowerCase() !=
            "null") {
      textStatus = widget.dataPesanan['status'].toString().trim().toUpperCase();
    }

    if (textStatus.trim().isEmpty) {
      textStatus = "DIPROSES";
    }

    Color statusColor = _getStatusColor(textStatus);

    String catatan =
        _infoLengkap['catatan']?.toString() ??
        widget.dataPesanan['catatan']?.toString() ??
        "";
    if (catatan.trim().toLowerCase() == "null" || catatan.trim().isEmpty) {
      catatan = "";
    }

    bool isCashBelumLunas = metode == 'CASH';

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
              child: _isLoadingData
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
                                  "Pelanggan",
                                  style: TextStyle(
                                    color: Colors.black54,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  nama,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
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
                                  tanggalTampil,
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
                                  metode,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Color(0xFF019E35),
                                  ),
                                ),

                                if (metode.contains('QRIS')) ...[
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
                                  int qty =
                                      (double.tryParse(
                                                item['qty']?.toString() ??
                                                    item['jumlah']
                                                        ?.toString() ??
                                                    "1",
                                              ) ??
                                              1)
                                          .toInt();
                                  int subtotalDb =
                                      (double.tryParse(
                                                item['subtotal']?.toString() ??
                                                    "0",
                                              ) ??
                                              0)
                                          .toInt();
                                  int harga =
                                      (double.tryParse(
                                                item['harga']?.toString() ??
                                                    "0",
                                              ) ??
                                              0)
                                          .toInt();

                                  if (harga == 0 && qty > 0)
                                    harga = subtotalDb ~/ qty;
                                  int subtotal = qty * harga;

                                  String namaGambar =
                                      item['gambar']?.toString() ?? "";
                                  String imageUrl =
                                      "${ApiConfig.baseUrl}/tampil_gambar.php?file=$namaGambar";

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 15),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: Container(
                                            color: Colors.grey.shade200,
                                            child: Image.network(
                                              imageUrl,
                                              width: 60,
                                              height: 60,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                  ) => Container(
                                                    width: 60,
                                                    height: 60,
                                                    color: Colors.grey.shade300,
                                                    child: const Icon(
                                                      Icons.fastfood,
                                                      color: Colors.grey,
                                                      size: 25,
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
                                                item['nama_produk']
                                                        ?.toString() ??
                                                    'Produk',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                "$qty x Rp ${_formatRupiah(harga)}",
                                                style: const TextStyle(
                                                  color: Colors.black54,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          "Rp ${_formatRupiah(subtotal)}",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                            color: Colors.black87,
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

            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 15,
                    offset: Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: _isLoadingProses
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF019E35),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Tindakan Admin",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12),

                          if (isCashBelumLunas) ...[
                            SizedBox(
                              width: double.infinity,
                              height: 45,
                              child: ElevatedButton.icon(
                                onPressed: () => _prosesAksi(
                                  'lunas',
                                  'Pesanan ditandai LUNAS dan masuk ke antrean Hijau!',
                                ),
                                icon: const Icon(
                                  Icons.check_circle_outline,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                label: const Text(
                                  "Tandai Sudah Dibayar",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF97316),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 45,
                                  child: OutlinedButton(
                                    onPressed: _konfirmasiBatal,
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Colors.red),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: const Text(
                                      "Batalkan",
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: SizedBox(
                                  height: 45,
                                  child: ElevatedButton(
                                    onPressed: () => _prosesAksi(
                                      'selesai',
                                      'Pesanan Selesai diproses!',
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF019E35),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: const Text(
                                      "Selesai",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
