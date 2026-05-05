import 'package:flutter/material.dart';
// JALUR IMPORT SUDAH DIPERBAIKI SESUAI FOLDERMU:
import 'auth/login_admin.dart';
import 'auth/login_customer.dart';

class HalamanGetStarted extends StatefulWidget {
  const HalamanGetStarted({super.key});
  @override
  HalamanGetStartedState createState() => HalamanGetStartedState();
}

class HalamanGetStartedState extends State<HalamanGetStarted> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/get_started/bg_dawet.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 100, left: 40),
                child: Text(
                  "Hallo\nDjawara’s",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(color: Colors.black54, blurRadius: 10)],
                  ),
                ),
              ),
              const Spacer(),

              // ==========================================
              // TOMBOL MASUK BERANDA -> MENGARAH KE LOGIN CUSTOMER
              // ==========================================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  onPressed: () {
                    // Pindah ke halaman Login Customer
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HalamanLoginCustomer(),
                      ),
                    );
                  },
                  child: const Text(
                    "Mulai Belanja",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // ==========================================
              // TOMBOL LOGIN ADMIN
              // ==========================================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF019E35),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  onPressed: () {
                    // Pindah ke halaman Login Admin
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HalamanLoginAdmin(),
                      ),
                    );
                  },
                  child: const Text(
                    "Login Admin",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
