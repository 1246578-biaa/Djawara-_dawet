import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config.dart';
import 'beranda.dart';
import 'menu_customer.dart';
import 'profil_customer.dart';
import 'detail_pesanan_customer.dart';

class HalamanRiwayatPesananCustomer extends StatefulWidget {
  const HalamanRiwayatPesananCustomer({super.key});

  @override
  State<HalamanRiwayatPesananCustomer> createState() =>
      _HalamanRiwayatPesananCustomerState();
}

class _HalamanRiwayatPesananCustomerState
    extends State<HalamanRiwayatPesananCustomer> {
  List<dynamic> _riwayatPesanan = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _ambilDataRiwayat();
  }

  Future<void> _ambilDataRiwayat() async {
    setState(() => _isLoading = true);
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String idUser = prefs.getString('id_user') ?? "0";

      final response = await http.get(
        Uri.parse(
          "${ApiConfig.baseUrl}/pesanan/get_riwayat.php?user_id=$idUser",
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            _riwayatPesanan = data['data'];
            _isLoading = false;
          });
        } else {
          setState(() {
            _riwayatPesanan = [];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print("Error ambil riwayat: $e");
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal memuat riwayat")));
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

  String _buatInvoice(String dateTimeStr, String id) {
    try {
      DateTime dt = DateTime.parse(dateTimeStr);
      String tahun = dt.year.toString();
      String bulan = dt.month.toString().padLeft(2, '0');
      String hari = dt.day.toString().padLeft(2, '0');
      String paddedId = id.toString().padLeft(3, '0');
      return "#INV-$tahun$bulan$hari-$paddedId";
    } catch (e) {
      return "#INV-$id";
    }
  }

  String _formatRupiah(int nominal) {
    return nominal.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase().trim()) {
      case 'selesai':
        return const Color(0xFF019E35);
      case 'dibatalkan':
        return const Color(0xFFD32F2F);
      case 'diproses':
      case 'menunggu':
      default:
        return const Color(0xFFF57C00); // Orange untuk proses
    }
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
      backgroundColor: const Color(0xFFFFF1FA),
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
                ],
              ),
            ),
            Container(
              color: const Color(0xFF025D20),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: const Text(
                "Riwayat Pesanan",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                color: const Color(0xFF019E35),
                onRefresh: _ambilDataRiwayat,
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF019E35),
                        ),
                      )
                    : _riwayatPesanan.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 150),
                          Center(
                            child: Text(
                              "Belum ada pesanan nih...",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(
                          left: 20,
                          right: 20,
                          top: 15,
                          bottom: 20,
                        ),
                        itemCount: _riwayatPesanan.length,
                        itemBuilder: (context, index) {
                          var data = _riwayatPesanan[index];
                          return _buildOrderCard(data);
                        },
                      ),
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
              "Beranda",
              "assets/navbar/nav_dash.png",
              false,
              () {
                Navigator.pushReplacement(
                  context,
                  _animasiPindahHalaman(const HalamanBeranda()),
                );
              },
            ),
            _buildBottomNavItemOval(
              "Menu",
              "assets/navbar/nav_produk.png",
              false,
              () {
                Navigator.pushReplacement(
                  context,
                  _animasiPindahHalaman(const HalamanMenuCustomer()),
                );
              },
            ),
            _buildBottomNavItemOval(
              "Riwayat",
              "assets/navbar/nav_riwayat.png",
              true,
              () {},
            ),
            _buildBottomNavItemOval(
              "Profil",
              "assets/navbar/nav_profil.png",
              false,
              () {
                Navigator.pushReplacement(
                  context,
                  _animasiPindahHalaman(const HalamanProfilCustomer()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> data) {
    // ==========================================
    // FIX: LOGIKA STATUS DIPERKUAT (ANTI-HILANG)
    // ==========================================
    String rawStatus = data['status_pesanan']?.toString() ?? 'diproses';
    if (rawStatus.trim().isEmpty || rawStatus.toLowerCase() == "null") {
      rawStatus = 'diproses';
    }

    Color statusColor = _getStatusColor(rawStatus);
    String imageUrl =
        "${ApiConfig.baseUrl}/tampil_gambar.php?file=${data['gambar']}";
    int totalHarga = double.parse(data['total_harga'].toString()).toInt();
    String tglFormat = _formatTanggal(data['tanggal_pesan']);
    String noInvoice = _buatInvoice(
      data['tanggal_pesan'],
      data['order_id'].toString(),
    );

    String namaCover = data['nama_produk'] ?? 'Produk';

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              imageUrl,
              width: 79,
              height: 101,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 79,
                height: 101,
                color: Colors.grey.shade300,
                child: const Icon(Icons.fastfood, color: Colors.grey),
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      noInvoice,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      rawStatus, // FIX: Pakai variabel yang sudah diamankan
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  tglFormat,
                  style: const TextStyle(color: Colors.black45, fontSize: 10),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(
                    thickness: 1,
                    color: Colors.black12,
                    height: 1,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        namaCover,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const Text(
                      "Total",
                      style: TextStyle(fontSize: 10, color: Colors.black54),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Total ${data['total_item']} items",
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "Rp ${_formatRupiah(totalHarga)}",
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox(
                    height: 32,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                HalamanDetailPesananCustomer(dataPesanan: data),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF019E35),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Lihat Detail",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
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
