import 'package:flutter/material.dart';
import 'dart:async';
import 'package:url_launcher/url_launcher.dart';
import 'profil_customer.dart';
import 'menu_customer.dart';
import 'riwayat_customer.dart'; // Import halaman riwayat

class HalamanBeranda extends StatefulWidget {
  const HalamanBeranda({super.key});

  @override
  State<HalamanBeranda> createState() => _HalamanBerandaState();
}

class _HalamanBerandaState extends State<HalamanBeranda> {
  int _currentMainSlider = 0;
  int _currentBannerSlider = 0;

  final PageController _pageControllerMain = PageController();
  final PageController _pageControllerBanner = PageController();
  Timer? _timerMain;
  Timer? _timerBanner;

  final List<String> mainSliders = [
    "assets/beranda/slider_utama_1.png",
    "assets/beranda/slider_utama_2.png",
    "assets/beranda/slider_utama_3.png",
  ];

  final List<String> bannerSliders = [
    "assets/beranda/slider_banner_1.png",
    "assets/beranda/slider_banner_2.png",
    "assets/beranda/slider_banner_3.png",
  ];

  @override
  void initState() {
    super.initState();
    _timerMain = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_currentMainSlider < mainSliders.length - 1) {
        _currentMainSlider++;
      } else {
        _currentMainSlider = 0;
      }
      _pageControllerMain.animateToPage(
        _currentMainSlider,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeIn,
      );
    });

    _timerBanner = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_currentBannerSlider < bannerSliders.length - 1) {
        _currentBannerSlider++;
      } else {
        _currentBannerSlider = 0;
      }
      _pageControllerBanner.animateToPage(
        _currentBannerSlider,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeIn,
      );
    });
  }

  @override
  void dispose() {
    _timerMain?.cancel();
    _timerBanner?.cancel();
    _pageControllerMain.dispose();
    _pageControllerBanner.dispose();
    super.dispose();
  }

  Future<void> _bukaLink(String jenis) async {
    String urlString = '';
    if (jenis == 'map') {
      urlString = 'https://maps.app.goo.gl/LBkMv3mmSGq6GLBd6';
    } else if (jenis == 'tiktok') {
      urlString = 'https://www.tiktok.com/@djawaradawet786';
    } else if (jenis == 'facebook') {
      urlString = 'https://www.facebook.com/djawaradawet';
    } else if (jenis == 'instagram') {
      urlString = 'https://www.instagram.com/djawaradawet';
    }

    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal membuka link!")));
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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFF019E35),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(30),
                  ),
                ),
                padding: const EdgeInsets.only(
                  top: 15,
                  left: 20,
                  right: 20,
                  bottom: 35,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: Image.asset(
                        "assets/global/logo_putih.png",
                        height: 45,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 25),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF045A2E),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            "assets/beranda/icon_leaf.png",
                            height: 38,
                          ),
                          const SizedBox(width: 15),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Selamat datang di Djawara Dawet!",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "Nikmati kesegaran dawet pilihan terbaik.",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    SizedBox(
                      height: 350,
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(25),
                            child: PageView.builder(
                              controller: _pageControllerMain,
                              itemCount: mainSliders.length,
                              onPageChanged: (index) =>
                                  setState(() => _currentMainSlider = index),
                              itemBuilder: (context, index) {
                                return Image.asset(
                                  mainSliders[index],
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                );
                              },
                            ),
                          ),
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(25),
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Colors.black.withOpacity(0.85),
                                    Colors.transparent,
                                  ],
                                  stops: const [0.0, 0.7],
                                ),
                              ),
                              padding: const EdgeInsets.all(25),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Nikmati\nKesegaran\nDawet",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 30,
                                      fontWeight: FontWeight.bold,
                                      height: 1.1,
                                    ),
                                  ),
                                  SizedBox(height: 15),
                                  Text(
                                    "Segarkan harimu dengan\ndawet pilihan terbaik!\nPesan dengan mudah,\ncepat, dan tanpa antre\nlangsung dari\ngenggamanmu.",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 20,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                mainSliders.length,
                                (index) =>
                                    _buildDot(index == _currentMainSlider),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 25,
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 110,
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: PageView.builder(
                              controller: _pageControllerBanner,
                              itemCount: bannerSliders.length,
                              onPageChanged: (index) =>
                                  setState(() => _currentBannerSlider = index),
                              itemBuilder: (context, index) {
                                return Image.asset(
                                  bannerSliders[index],
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                );
                              },
                            ),
                          ),
                          Positioned(
                            bottom: 10,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                bannerSliders.length,
                                (index) =>
                                    _buildDot(index == _currentBannerSlider),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 4,
                          child: InkWell(
                            onTap: () => _bukaLink('map'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFEFEF),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.map_outlined,
                                    size: 70,
                                    color: Colors.green.shade700,
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    "Jl.Kartini No.7",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          flex: 5,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              _buildSosmedBtn(
                                "assets/sosmed/icon_tiktok.png",
                                "@djawara dawet 786",
                                () => _bukaLink('tiktok'),
                              ),
                              const SizedBox(height: 6),
                              _buildSosmedBtn(
                                "assets/sosmed/icon_fb.png",
                                "Djawara Dawet",
                                () => _bukaLink('facebook'),
                              ),
                              const SizedBox(height: 6),
                              _buildSosmedBtn(
                                "assets/sosmed/icon_ig.png",
                                "@djawaradawet",
                                () => _bukaLink('instagram'),
                              ),
                            ],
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

      // ==========================================
      // NAVBAR BERANDA (FULL PROTOTYPE)
      // ==========================================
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
              true,
              () {},
            ), // AKTIF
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

  Widget _buildDot(bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      height: 6,
      width: isActive ? 15 : 6,
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.white54,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _buildSosmedBtn(String iconPath, String handle, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Image.asset(iconPath, height: 38),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFEFEFEF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                handle,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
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
