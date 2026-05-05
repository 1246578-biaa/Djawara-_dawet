import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../get_started.dart';
import '../../config.dart';

class HalamanDashboardCepat extends StatefulWidget {
  const HalamanDashboardCepat({super.key});
  @override
  HalamanDashboardCepatState createState() => HalamanDashboardCepatState();
}

class HalamanDashboardCepatState extends State<HalamanDashboardCepat> {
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
      // Pastikan API memanggil dari /dashboard/dashboard.php sesuai struktur folder barumu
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

  // WIDGET KARTU STATISTIK (Tidak diubah)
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

  // FUNGSI LOGOUT KE GET STARTED
  void processLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HalamanGetStarted()),
      (route) => false,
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
                  // =========================================================
                  // 1. BAGIAN HEADER FIXED (DISAMAKAN DENGAN DASHBOARD ADMIN TAPI TANPA PROFIL)
                  // =========================================================
                  Container(
                    color: const Color(0xFF019E35),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft, // LOGO TETAP DI KIRI
                      child: Image.asset(
                        "assets/global/logo_putih.png",
                        height: 45,
                        fit: BoxFit.contain,
                      ),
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
                      "Dashboard Quick-View", // Teks disesuaikan
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  // =========================================================
                  // BAGIAN BAWAH YANG BISA DI-SCROLL
                  // =========================================================
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 15),

                          // KARTU STATISTIK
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

                          // ==========================================
                          // DIAGRAM 1: GRAFIK TREN PENJUALAN
                          // ==========================================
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
                                  "*Membaca data: Angka di atas batang menunjukkan jumlah pesanan masuk setiap harinya. Gunakan data ini untuk memantau hari teramai.",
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

                          // ==========================================
                          // TOP 3 PRODUK TERLARIS (DIJADIKAN HORIZONTAL SCROLL)
                          // ==========================================
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              "Top 3 Produk Terlaris",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),

                          // MEMBUNGKUS ROW DENGAN SINGLECHILDSCROLLVIEW
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Row(
                                children: [
                                  _buildTopProductImageCard(
                                    "Dawet Original",
                                    "assets/dashboard_cepat/dawet.png",
                                  ),
                                  const SizedBox(
                                    width: 15,
                                  ), // Jarak antar kartu
                                  _buildTopProductImageCard(
                                    "Ketan Bubuk",
                                    "assets/dashboard_cepat/ketan.png",
                                  ),
                                  const SizedBox(
                                    width: 15,
                                  ), // Jarak antar kartu
                                  _buildTopProductImageCard(
                                    "Taro Special",
                                    "assets/dashboard_cepat/sitaro.png",
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 25),

                          // ==========================================
                          // DIAGRAM 2: PIE CHART PROPORSI PENJUALAN
                          // ==========================================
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
                                  "*Membaca data: Diagram ini menunjukkan persentase produk yang paling banyak dibeli. Gunakan sebagai panduan stok bahan baku.",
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
                                            // Nama diupdate agar seragam dengan dashboard utama
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.circle,
                                                  color: Colors.blue,
                                                  size: 14,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    "Dawet",
                                                    style: const TextStyle(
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
                                              children: [
                                                const Icon(
                                                  Icons.circle,
                                                  color: Colors.orange,
                                                  size: 14,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    "Ketan",
                                                    style: const TextStyle(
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
                                              children: [
                                                const Icon(
                                                  Icons.circle,
                                                  color: Colors.green,
                                                  size: 14,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    "Sitaroo",
                                                    style: const TextStyle(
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

                          // ==========================================
                          // TOMBOL AKSES PENUH (Desain Shadow Putih-Hitam)
                          // ==========================================
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 6,
                                  offset: Offset(0, 3),
                                ),
                              ],
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white, // Latar putih
                                foregroundColor: Colors.black, // Teks hitam
                                minimumSize: const Size(double.infinity, 55),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                elevation:
                                    0, // Elevation dimatikan karena pakai boxShadow manual
                              ),
                              onPressed: processLogout, // Menuju Get Started
                              child: const Text(
                                "Akses Penuh? Gunakan Login Masuk!",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // WIDGET KOTAK TOP PRODUK DENGAN FOTO (Sesuai Figma)
  Widget _buildTopProductImageCard(String title, String imagePath) {
    return Container(
      width: 110, // Sedikit diperlebar agar teks tidak terlalu sempit
      height: 130, // Ditinggikan sedikit
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              imagePath,
              height: 65,
              width: 65,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 65,
                width: 65,
                color: Colors.grey.shade200,
                child: const Icon(Icons.image, color: Colors.grey, size: 30),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              maxLines: 2, // Mengizinkan teks turun 2 baris kalau kepanjangan
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
