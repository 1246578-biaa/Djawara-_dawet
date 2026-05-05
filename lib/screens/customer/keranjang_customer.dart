import 'package:flutter/material.dart';
import '../../config.dart';
import 'checkout_customer.dart';

class HalamanKeranjangCustomer extends StatefulWidget {
  final List<dynamic> listProduk;
  const HalamanKeranjangCustomer({super.key, required this.listProduk});

  @override
  State<HalamanKeranjangCustomer> createState() =>
      _HalamanKeranjangCustomerState();
}

class _HalamanKeranjangCustomerState extends State<HalamanKeranjangCustomer> {
  late List<Map<String, dynamic>> _itemKeranjang;

  @override
  void initState() {
    super.initState();
    _itemKeranjang = widget.listProduk.map((item) {
      final mapItem = Map<String, dynamic>.from(item as Map);
      return {...mapItem, 'qty': mapItem['qty'] ?? 1};
    }).toList();
  }

  int get _totalHarga => _itemKeranjang.fold(0, (sum, item) {
    int harga = double.parse(item['harga'].toString()).toInt();
    return sum + (harga * (item['qty'] as int));
  });

  // FIX: Kunci tombol + agar tidak melebihi stok saat di keranjang
  void _updateQty(int index, int delta) {
    setState(() {
      int currentQty = _itemKeranjang[index]['qty'];
      int stokMaksimal =
          int.tryParse(_itemKeranjang[index]['stok'].toString()) ?? 0;
      int newQty = currentQty + delta;

      if (newQty > stokMaksimal) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Stok maksimum tercapai!"),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 1),
          ),
        );
        return;
      }

      if (newQty > 0) {
        _itemKeranjang[index]['qty'] = newQty;
      }
    });
  }

  void _hapusItem(int index) {
    setState(() => _itemKeranjang.removeAt(index));
  }

  String _formatRupiah(int nominal) {
    return nominal.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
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
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          backgroundColor: const Color(0xFF019E35),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 22,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            "Keranjang Saya",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(
              top: 20,
              left: 20,
              right: 20,
              bottom: 15,
            ),
            padding: const EdgeInsets.symmetric(vertical: 12),
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFEBEBEB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF019E35), width: 1.5),
            ),
            child: const Center(
              child: Text(
                "Cek Kembali Pesananmu",
                style: TextStyle(
                  color: Color(0xFF019E35),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          Expanded(
            child: _itemKeranjang.isEmpty
                ? const Center(
                    child: Text(
                      "Keranjang kosong",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBEBEB),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListView.separated(
                      padding: const EdgeInsets.all(15),
                      itemCount: _itemKeranjang.length,
                      separatorBuilder: (c, i) => const Divider(
                        color: Colors.black12,
                        height: 30,
                        thickness: 1,
                      ),
                      itemBuilder: (context, index) {
                        var item = _itemKeranjang[index];
                        String imageUrl =
                            "${ApiConfig.baseUrl}/tampil_gambar.php?file=${item['gambar']}";
                        int hargaItem = double.parse(
                          item['harga'].toString(),
                        ).toInt();

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                imageUrl,
                                width: 79,
                                height: 101,
                                fit: BoxFit.cover,
                                errorBuilder: (c, e, s) => Container(
                                  width: 79,
                                  height: 101,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item['nama_produk'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => _hapusItem(index),
                                        child: Image.asset(
                                          "assets/navbar/icon_delete.png",
                                          height: 18,
                                          color: Colors.red,
                                          errorBuilder: (c, e, s) => const Icon(
                                            Icons.delete_outline,
                                            color: Colors.red,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "Rp. ${_formatRupiah(hargaItem)}",
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: Colors.black87,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          "Tersedia : ${item['stok']}",
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Colors.black12,
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          children: [
                                            GestureDetector(
                                              onTap: () =>
                                                  _updateQty(index, -1),
                                              child: const Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                ),
                                                child: Text(
                                                  "−",
                                                  style: TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.w900,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Text(
                                              "${item['qty']}",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 14,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () => _updateQty(index, 1),
                                              child: const Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                ),
                                                child: Text(
                                                  "+",
                                                  style: TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w900,
                                                    color: Colors.black87,
                                                  ),
                                                ),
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
                          ],
                        );
                      },
                    ),
                  ),
          ),
          const SizedBox(height: 20),
        ],
      ),
      bottomNavigationBar: Container(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 25),
        decoration: const BoxDecoration(color: Color(0xFF019E35)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Rp. ${_formatRupiah(_totalHarga)}",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            ElevatedButton(
              onPressed: _itemKeranjang.isEmpty
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        _animasiPindahHalaman(
                          HalamanCheckoutCustomer(
                            keranjang: _itemKeranjang,
                            totalHarga: _totalHarga,
                          ),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF025D20),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
              ),
              child: const Text(
                "Checkout",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
