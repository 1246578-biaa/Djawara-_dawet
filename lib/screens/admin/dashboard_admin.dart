import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart'; // FIX: Import SharedPreferences
import '../get_started.dart';
import '../../config.dart';
import 'produk_admin.dart';
import 'kasir_admin.dart'; // FIX: Import Kasir
import 'laporan_admin.dart'; // FIX: Import Laporan
import 'kelola_pengguna_admin.dart';

class HalamanDashboardAdmin extends StatefulWidget {
  const HalamanDashboardAdmin({super.key});
  @override
  HalamanDashboardAdminState createState() => HalamanDashboardAdminState();
}

class HalamanDashboardAdminState extends State<HalamanDashboardAdmin> {
  int pesananTerproses = 0;
  double penjualanHarian = 0.0;
  double rataRataPenjualan = 0.0;

  double dawetTerjual = 0;
  double ketanTerjual = 0;
  double sitarooTerjual = 0;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    try {
      var url = Uri.parse("${ApiConfig.baseUrl}/dashboard/dashboard.php");
      var response = await http.get(url);
      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        setState(() {
          pesananTerproses = int.parse(data['pesanan_terproses'].toString());
          penjualanHarian = double.parse(data['penjualan_harian'].toString());
          rataRataPenjualan = double.parse(data['rata_rata'].toString());

          dawetTerjual = double.parse(data['pie_chart']['dawet'].toString());
          ketanTerjual = double.parse(data['pie_chart']['ketan'].toString());
          sitarooTerjual = double.parse(
            data['pie_chart']['sitaroo'].toString(),
          );

          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget buildStatCard(
    String title,
    String subtitle,
    String iconPath,
    Color bgColor,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Image.asset(iconPath, height: 40),
          const SizedBox(width: 25),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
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

      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.green),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    color: const Color(0xFF019E35),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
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
                                  Icon(
                                    Icons.logout,
                                    color: Colors.red,
                                    size: 20,
                                  ),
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: const Text(
                      "Dashboard Utama",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 15),

                          buildStatCard(
                            "Pesanan Terproses",
                            "$pesananTerproses Pesanan",
                            "assets/global/icon_box.png",
                            const Color(0xFFEBFE44),
                          ),
                          buildStatCard(
                            "Total Penjualan Harian",
                            "Rp ${penjualanHarian.toStringAsFixed(0)}",
                            "assets/global/icon_trend.png",
                            const Color(0xFFD9FDD3),
                          ),
                          buildStatCard(
                            "Rata-rata penjualan",
                            "Rp ${rataRataPenjualan.toStringAsFixed(0)}",
                            "assets/global/icon_dollar.png",
                            const Color(0xFFB4F94B),
                          ),

                          const SizedBox(height: 25),

                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Grafik Tren Penjualan Harian",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "*Membaca data: Angka di atas batang menunjukkan jumlah total pesanan yang masuk pada hari tersebut. Gunakan data ini untuk memantau hari teramai.",
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.black54,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),

                          Container(
                            height: 160,
                            padding: const EdgeInsets.only(
                              right: 20,
                              bottom: 10,
                            ),
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY: 90,
                                barTouchData: BarTouchData(
                                  enabled: false,
                                  touchTooltipData: BarTouchTooltipData(
                                    getTooltipColor: (group) =>
                                        Colors.transparent,
                                    tooltipPadding: const EdgeInsets.all(0),
                                    tooltipMargin: 2,
                                    getTooltipItem:
                                        (group, groupIndex, rod, rodIndex) {
                                          return BarTooltipItem(
                                            rod.toY.toInt().toString(),
                                            const TextStyle(
                                              color: Colors.black87,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          );
                                        },
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  show: true,
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        const days = [
                                          'S',
                                          'S',
                                          'R',
                                          'K',
                                          'J',
                                          'S',
                                          'M',
                                        ];
                                        return Text(
                                          days[value.toInt() % 7],
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Colors.black54,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 35,
                                      interval: 20,
                                      getTitlesWidget: (value, meta) => Text(
                                        value.toInt().toString(),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                gridData: const FlGridData(show: false),
                                borderData: FlBorderData(
                                  show: true,
                                  border: Border.all(color: Colors.black12),
                                ),
                                barGroups: [
                                  BarChartGroupData(
                                    x: 0,
                                    showingTooltipIndicators: [0],
                                    barRods: [
                                      BarChartRodData(
                                        toY: 39,
                                        color: const Color(0xFFE07C9E),
                                        width: 18,
                                        borderRadius: BorderRadius.zero,
                                      ),
                                    ],
                                  ),
                                  BarChartGroupData(
                                    x: 1,
                                    showingTooltipIndicators: [0],
                                    barRods: [
                                      BarChartRodData(
                                        toY: 62,
                                        color: const Color(0xFFE07C9E),
                                        width: 18,
                                        borderRadius: BorderRadius.zero,
                                      ),
                                    ],
                                  ),
                                  BarChartGroupData(
                                    x: 2,
                                    showingTooltipIndicators: [0],
                                    barRods: [
                                      BarChartRodData(
                                        toY: 48,
                                        color: const Color(0xFFE07C9E),
                                        width: 18,
                                        borderRadius: BorderRadius.zero,
                                      ),
                                    ],
                                  ),
                                  BarChartGroupData(
                                    x: 3,
                                    showingTooltipIndicators: [0],
                                    barRods: [
                                      BarChartRodData(
                                        toY: 45,
                                        color: const Color(0xFFE07C9E),
                                        width: 18,
                                        borderRadius: BorderRadius.zero,
                                      ),
                                    ],
                                  ),
                                  BarChartGroupData(
                                    x: 4,
                                    showingTooltipIndicators: [0],
                                    barRods: [
                                      BarChartRodData(
                                        toY: 73,
                                        color: const Color(0xFFE07C9E),
                                        width: 18,
                                        borderRadius: BorderRadius.zero,
                                      ),
                                    ],
                                  ),
                                  BarChartGroupData(
                                    x: 5,
                                    showingTooltipIndicators: [0],
                                    barRods: [
                                      BarChartRodData(
                                        toY: 50,
                                        color: const Color(0xFFE07C9E),
                                        width: 18,
                                        borderRadius: BorderRadius.zero,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 25),

                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Proporsi Produk Terlaris",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "*Membaca data: Diagram ini menunjukkan persentase produk yang paling banyak dibeli.",
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.black54,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),

                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            padding: const EdgeInsets.symmetric(
                              vertical: 20,
                              horizontal: 15,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child:
                                (dawetTerjual == 0 &&
                                    ketanTerjual == 0 &&
                                    sitarooTerjual == 0)
                                ? const Center(
                                    child: Text(
                                      "Belum ada data penjualan",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      SizedBox(
                                        width: 120,
                                        height: 120,
                                        child: PieChart(
                                          PieChartData(
                                            sections: [
                                              PieChartSectionData(
                                                color: Colors.blue,
                                                value: dawetTerjual,
                                                title:
                                                    '${((dawetTerjual / (dawetTerjual + ketanTerjual + sitarooTerjual)) * 100).toStringAsFixed(0)}%',
                                                radius: 50,
                                                titleStyle: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              PieChartSectionData(
                                                color: Colors.orange,
                                                value: ketanTerjual,
                                                title:
                                                    '${((ketanTerjual / (dawetTerjual + ketanTerjual + sitarooTerjual)) * 100).toStringAsFixed(0)}%',
                                                radius: 50,
                                                titleStyle: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              PieChartSectionData(
                                                color: Colors.green,
                                                value: sitarooTerjual,
                                                title:
                                                    '${((sitarooTerjual / (dawetTerjual + ketanTerjual + sitarooTerjual)) * 100).toStringAsFixed(0)}%',
                                                radius: 50,
                                                titleStyle: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                            sectionsSpace: 2,
                                            centerSpaceRadius: 0,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 20),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Row(
                                              children: const [
                                                Icon(
                                                  Icons.circle,
                                                  color: Colors.blue,
                                                  size: 14,
                                                ),
                                                SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    "Dawet",
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            Row(
                                              children: const [
                                                Icon(
                                                  Icons.circle,
                                                  color: Colors.orange,
                                                  size: 14,
                                                ),
                                                SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    "Ketan",
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            Row(
                                              children: const [
                                                Icon(
                                                  Icons.circle,
                                                  color: Colors.green,
                                                  size: 14,
                                                ),
                                                SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    "Sitaroo",
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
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
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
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
              true,
              () {},
            ),
            _buildBottomNavItemOval(
              "Produk",
              "assets/navbar/nav_produk.png",
              false,
              () => Navigator.pushReplacement(
                context,
                _animasiPindahHalaman(const HalamanProdukAdmin()),
              ),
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
