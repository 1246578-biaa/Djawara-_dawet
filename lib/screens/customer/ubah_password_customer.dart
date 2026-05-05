import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../config.dart';

class HalamanUbahPasswordCustomer extends StatefulWidget {
  final Map<String, dynamic> dataUser;
  const HalamanUbahPasswordCustomer({super.key, required this.dataUser});

  @override
  State<HalamanUbahPasswordCustomer> createState() =>
      _HalamanUbahPasswordCustomerState();
}

class _HalamanUbahPasswordCustomerState
    extends State<HalamanUbahPasswordCustomer> {
  final TextEditingController _passLamaController = TextEditingController();
  final TextEditingController _passBaruController = TextEditingController();
  final TextEditingController _konfirmPassController = TextEditingController();

  bool _isLoading = false;
  bool _isObscureLama = true;
  bool _isObscureBaru = true;

  Future<void> _simpanPassword() async {
    if (_passBaruController.text != _konfirmPassController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Konfirmasi password baru tidak cocok!"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      var url = Uri.parse('${ApiConfig.baseUrl}/user/ubah_password.php');
      var response = await http.post(
        url,
        body: {
          'id': widget.dataUser['id'].toString(),
          'password_lama': _passLamaController.text,
          'password_baru': _passBaruController.text,
        },
      );

      var data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message']),
            backgroundColor: const Color(0xFF019E35),
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message']), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Kesalahan koneksi jaringan!"),
          backgroundColor: Colors.red,
        ),
      );
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF019E35),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Ubah Password",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const Icon(
              Icons.lock_reset_rounded,
              size: 80,
              color: Color(0xFF019E35),
            ),
            const SizedBox(height: 10),
            const Text(
              "Buat Password Baru",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              "Pastikan password barumu mudah diingat dan aman.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 40),

            _buildPasswordField(
              "Password Lama",
              _passLamaController,
              _isObscureLama,
              () => setState(() => _isObscureLama = !_isObscureLama),
            ),
            const SizedBox(height: 20),
            _buildPasswordField(
              "Password Baru",
              _passBaruController,
              _isObscureBaru,
              () => setState(() => _isObscureBaru = !_isObscureBaru),
            ),
            const SizedBox(height: 20),
            _buildPasswordField(
              "Konfirmasi Password Baru",
              _konfirmPassController,
              _isObscureBaru,
              () => setState(() => _isObscureBaru = !_isObscureBaru),
            ),

            const SizedBox(height: 50),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _simpanPassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF019E35),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Update Password",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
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

  Widget _buildPasswordField(
    String label,
    TextEditingController controller,
    bool isObscure,
    VoidCallback toggleVis,
  ) {
    return TextField(
      controller: controller,
      obscureText: isObscure,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 13, color: Colors.grey),
        prefixIcon: const Icon(
          Icons.lock_outline,
          color: Color(0xFF019E35),
          size: 20,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            isObscure ? Icons.visibility : Icons.visibility_off,
            color: Colors.grey,
            size: 20,
          ),
          onPressed: toggleVis,
        ),
        filled: true,
        fillColor: const Color(0xFFFFF1FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF019E35), width: 1.5),
        ),
      ),
    );
  }
}
