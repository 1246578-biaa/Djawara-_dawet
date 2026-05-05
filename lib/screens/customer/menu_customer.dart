import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../config.dart';
import '../get_started.dart';
import 'beranda.dart';
import 'profil_customer.dart';
import 'keranjang_customer.dart';
import 'riwayat_customer.dart';

class HalamanMenuCustomer extends StatefulWidget {
  const HalamanMenuCustomer({super.key});

  @override
  State<HalamanMenuCustomer> createState() => _HalamanMenuCustomerState();
}

class _HalamanMenuCustomerState extends State<HalamanMenuCustomer> {
  String _kategoriAktif = "Semua";
  String _searchQuery = "";

  List _listProduk = [];
  bool _isLoading = true;

  final Map<String, int> _keranjang = {};

  @override
  void initState() {
    super.initState();
    _ambilDataProduk();
  }

  Future<void> _ambilDataProduk() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(
        Uri.parse("${ApiConfig.baseUrl}/produk/get_produk.php"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          setState(() {
            _listProduk = data['data'];
            _isLoading = false;
          });
        } else {
          _tampilkanError("Error Database: ${data['message']}");
        }
      }
    } catch (e) {
      print("Error ambil data: $e");
      _tampilkanError("Gagal terhubung ke Database. Cek IP & XAMPP!");
    }
  }

  void _tampilkanError(String pesan) {
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _updateItem(String idProduk, int delta) {
    setState(() {
      final produk = _listProduk.firstWhere(
        (p) => p['id'].toString() == idProduk,
      );
      int stokMaksimal = int.tryParse(produk['stok'].toString()) ?? 0;

      int current = _keranjang[idProduk] ?? 0;
      int newQty = current + delta;

      if (newQty > stokMaksimal) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Stok tidak mencukupi!"),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 1),
          ),
        );
        return;
      }

      if (newQty <= 0) {
        _keranjang.remove(idProduk);
      } else {
        _keranjang[idProduk] = newQty;
      }
    });
  }

  int get _totalItem => _keranjang.values.fold(0, (sum, item) => sum + item);

  // FUNGSI UNTUK MEMBUKA HALAMAN KERANJANG
  Future<void> _bukaKeranjang() async {
    if (_totalItem == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Keranjang masih kosong!",
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Color(0xFF019E35),
        ),
      );
      return;
    }

    List<Map<String, dynamic>> keranjangData = [];
    _keranjang.forEach((id, qty) {
      final item = _listProduk.firstWhere((p) => p['id'].toString() == id);
      keranjangData.add({
        'id': item['id'],
        'nama_produk': item['nama_produk'],
        'harga': item['harga'],
        'gambar': item['gambar'],
        'stok': item['stok'],
        'qty': qty,
      });
    });

    await Navigator.push(
      context,
      _animasiPindahHalaman(
        HalamanKeranjangCustomer(listProduk: keranjangData),
      ),
    );
    _ambilDataProduk();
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
    List filteredList = _listProduk.where((item) {
      bool matchKategori =
          _kategoriAktif == "Semua" ||
          item['kategori'].toString().toLowerCase() ==
              _kategoriAktif.toLowerCase();
      bool matchSearch = item['nama_produk'].toString().toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      return matchKategori && matchSearch;
    }).toList();

    filteredList.sort((a, b) {
      int idA = int.tryParse(a['id'].toString()) ?? 0;
      int idB = int.tryParse(b['id'].toString()) ?? 0;
      return idA.compareTo(idB);
    });

    return Scaffold(
      backgroundColor: const Color(0xFFFFF1FA),
      body: SafeArea(
        child: Column(
          children: [
            // ==========================================
            // HEADER HIJAU + LOGO + IKON KERANJANG
            // ==========================================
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

                  // ICON KERANJANG DI POJOK KANAN ATAS
                  GestureDetector(
                    onTap: _bukaKeranjang,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Image.asset(
                          "assets/navbar/keranjang.png",
                          height: 28,
                          color: Colors
                              .white, // Jika icon aslinya hitam, ini akan mewarnainya putih
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.shopping_cart_outlined,
                                color: Colors.white,
                                size: 28,
                              ),
                        ),
                        if (_totalItem > 0)
                          Positioned(
                            top: -4,
                            right: -6,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Colors.red.shade600,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFF019E35),
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                "$_totalItem",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: const Color(0xFF025D20),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: const Text(
                "Semua Menu",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // TABS KATEGORI
            Container(
              color: Colors.white,
              width: double.infinity,
              padding: const EdgeInsets.only(top: 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildModernTab("Semua"),
                  _buildModernTab("Dawet"),
                  _buildModernTab("Ketan"),
                  _buildModernTab("Sitaroo"),
                ],
              ),
            ),

            // PENCARIAN
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Container(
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 2,
                ),
                child: Row(
                  children: [
                    Image.asset(
                      "assets/navbar/icon_search.png",
                      height: 20,
                      color: const Color(0xFF019E35),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                        decoration: const InputDecoration(
                          hintText: "Cari Dawet Favoritmu...",
                          hintStyle: TextStyle(
                            color: Colors.black38,
                            fontSize: 13,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // DAFTAR PRODUK (GRID)
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF019E35),
                      ),
                    )
                  : filteredList.isEmpty
                  ? const Center(
                      child: Text(
                        "Produk tidak ditemukan.",
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      // Bottom padding dikecilin karena popup keranjang bawah sudah musnah
                      padding: const EdgeInsets.only(
                        left: 20,
                        right: 20,
                        top: 5,
                        bottom: 20,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.53,
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 15,
                          ),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        return _buildProductCard(filteredList[index]);
                      },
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
              true,
              () {},
            ),
            _buildBottomNavItemOval(
              "Riwayat",
              "assets/navbar/nav_riwayat.png",
              false,
              () {
                Navigator.pushReplacement(
                  context,
                  _animasiPindahHalaman(const HalamanRiwayatPesananCustomer()),
                );
              },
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

  // ==========================================
  // KARTU PRODUK
  // ==========================================
  Widget _buildProductCard(Map<String, dynamic> item) {
    String idProduk = item['id'].toString();
    int qty = _keranjang[idProduk] ?? 0;
    String imageUrl =
        "${ApiConfig.baseUrl}/tampil_gambar.php?file=${item['gambar']}";

    String hargaFormat = double.parse(item['harga'].toString())
        .toInt()
        .toString()
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  color: Colors.grey.shade100,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => const Icon(
                      Icons.fastfood,
                      color: Colors.grey,
                      size: 50,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(
                top: 10,
                left: 4,
                right: 4,
                bottom: 4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['nama_produk'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Rp $hargaFormat",
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF019E35),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Tersedia : ${item['stok']}",
                    style: const TextStyle(fontSize: 10, color: Colors.black54),
                  ),
                  const SizedBox(height: 10),

                  qty == 0
                      ? SizedBox(
                          width: double.infinity,
                          height: 30,
                          child: OutlinedButton(
                            onPressed: () => _updateItem(idProduk, 1),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFF019E35),
                                width: 1.2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child: const Text(
                              "Tambah",
                              style: TextStyle(
                                color: Color(0xFF019E35),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        )
                      : Container(
                          height: 30,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFF019E35),
                              width: 1.2,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                onTap: () => _updateItem(idProduk, -1),
                                child: Container(
                                  width: 32,
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.remove,
                                    color: Color(0xFF019E35),
                                    size: 16,
                                  ),
                                ),
                              ),
                              Text(
                                "$qty",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: Colors.black87,
                                ),
                              ),
                              InkWell(
                                onTap: () => _updateItem(idProduk, 1),
                                child: Container(
                                  width: 32,
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.add,
                                    color: Color(0xFF019E35),
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernTab(String judul) {
    bool isAktif = _kategoriAktif == judul;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _kategoriAktif = judul),
        child: Container(
          color: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Column(
            children: [
              Text(
                judul,
                style: TextStyle(
                  color: isAktif ? const Color(0xFF019E35) : Colors.grey,
                  fontWeight: isAktif ? FontWeight.bold : FontWeight.normal,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 5),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 3,
                width: isAktif ? 40 : 0,
                decoration: BoxDecoration(
                  color: const Color(0xFF019E35),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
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
