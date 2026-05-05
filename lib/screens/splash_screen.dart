import 'package:flutter/material.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'get_started.dart';
import 'admin/dashboard_admin.dart';
import 'customer/beranda.dart';

class HalSplashScreen extends StatefulWidget {
  const HalSplashScreen({super.key});
  @override
  HalSplashScreenState createState() => HalSplashScreenState();
}

class HalSplashScreenState extends State<HalSplashScreen> {
  @override
  void initState() {
    super.initState();
    _cekStatusLogin();
  }

  // ==========================================
  // FIX: FUNGSI CEK AUTO LOGIN
  // ==========================================
  Future<void> _cekStatusLogin() async {
    // Beri waktu 3 detik untuk animasi splash screen
    await Future.delayed(const Duration(seconds: 3));

    // Buka brankas memori HP
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? idUser = prefs.getString('id_user');
    String? role = prefs.getString('role');

    if (!mounted) return;

    // Logika Auto Login
    if (idUser != null && idUser.isNotEmpty) {
      if (role == 'admin') {
        // Jika yang login kemarin Admin, langsung masuk Dashboard
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const HalamanDashboardAdmin(),
          ),
        );
      } else {
        // Jika yang login kemarin Customer, langsung masuk Beranda
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HalamanBeranda()),
        );
      }
    } else {
      // Jika memori kosong (belum login / habis logout), arahkan ke Get Started
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HalamanGetStarted()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF019E35), // Warna Hijau Full
      body: Center(
        child: Image.asset("assets/global/logo_putih.png", width: 200),
      ),
    );
  }
}
