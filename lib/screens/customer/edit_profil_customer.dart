import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config.dart';

class HalamanEditProfilCustomer extends StatefulWidget {
  final Map<String, dynamic> dataUser;
  const HalamanEditProfilCustomer({super.key, required this.dataUser});

  @override
  State<HalamanEditProfilCustomer> createState() =>
      _HalamanEditProfilCustomerState();
}

class _HalamanEditProfilCustomerState extends State<HalamanEditProfilCustomer> {
  late TextEditingController _namaController;
  late TextEditingController _usernameController;
  late TextEditingController _waController;
  String _avatarTerpilih = "";
  bool _isLoading = false;

  final List<String> _daftarAvatar = [
    'assets/avatar/avatar_1.png',
    'assets/avatar/avatar_2.png',
    'assets/avatar/avatar_3.png',
    'assets/avatar/avatar_4.png',
    'assets/avatar/avatar_5.png',
    'assets/avatar/avatar_6.png',
  ];

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(
      text: widget.dataUser['nama_lengkap'],
    );
    _usernameController = TextEditingController(
      text: widget.dataUser['username'],
    );
    _waController = TextEditingController(text: widget.dataUser['no_wa']);
    _avatarTerpilih =
        widget.dataUser['avatar'] ?? 'assets/avatar/avatar_default.png';
  }

  Future<void> _simpanProfil() async {
    setState(() => _isLoading = true);
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/user/update_profil.php'),
      );
      request.fields['id'] = widget.dataUser['id'].toString();
      request.fields['nama_lengkap'] = _namaController.text;
      request.fields['username'] = _usernameController.text; // Username dikirim
      request.fields['no_wa'] = _waController.text;
      request.fields['avatar'] = _avatarTerpilih;

      var response = await request.send();
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profil berhasil diperbarui!"),
            backgroundColor: Color(0xFF019E35),
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Gagal menyimpan profil"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Kesalahan koneksi"),
          backgroundColor: Colors.red,
        ),
      );
    }
    setState(() => _isLoading = false);
  }

  void _pilihAvatar(String path) {
    setState(() => _avatarTerpilih = path);
    Navigator.pop(context);
  }

  void _showBottomSheetAvatar() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Pilih Avatar Favoritmu",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF025D20),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                  ),
                  itemCount: _daftarAvatar.length,
                  itemBuilder: (context, index) {
                    bool isSelected = _avatarTerpilih == _daftarAvatar[index];
                    return GestureDetector(
                      onTap: () => _pilihAvatar(_daftarAvatar[index]),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF019E35)
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: CircleAvatar(
                          backgroundColor: Colors.grey.shade100,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Image.asset(
                              _daftarAvatar[index],
                              errorBuilder: (c, e, s) => Icon(
                                Icons.person,
                                color: Colors.grey.shade400,
                                size: 40,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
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
          "Pengaturan Profil",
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
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF1FA),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFFFF1FA),
                      width: 3,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Image.asset(
                        _avatarTerpilih,
                        errorBuilder: (c, e, s) => const Icon(
                          Icons.person,
                          size: 60,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _showBottomSheetAvatar,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF019E35),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.edit,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 35),
            _buildTextField(
              "Nama Lengkap Kamu",
              Icons.person_outline,
              _namaController,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              "Username",
              Icons.alternate_email,
              _usernameController,
            ), // Username sekarang bebas di edit
            const SizedBox(height: 20),
            _buildTextField(
              "Nomor WhatsApp",
              Icons.phone_android_outlined,
              _waController,
              isNumber: true,
            ),
            const SizedBox(height: 50),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _simpanProfil,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF019E35),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Simpan Profil Baru",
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

  Widget _buildTextField(
    String label,
    IconData icon,
    TextEditingController controller, {
    bool isNumber = false,
    bool enabled = true,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: isNumber ? TextInputType.phone : TextInputType.text,
      style: TextStyle(color: enabled ? Colors.black : Colors.grey),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 13, color: Colors.grey),
        prefixIcon: Icon(
          icon,
          color: enabled ? const Color(0xFF019E35) : Colors.grey,
          size: 20,
        ),
        filled: true,
        fillColor: enabled ? const Color(0xFFFFF1FA) : Colors.grey.shade100,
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
