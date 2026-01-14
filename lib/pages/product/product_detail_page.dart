import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_inventory_kel_4/models/product.dart';
import 'product_form_page.dart';

class ProductDetailPage extends StatelessWidget {
  final Product product;
  const ProductDetailPage({super.key, required this.product});

  // --- PALET WARNA (Sesuai LoginPage) ---
  final Color primaryAmber = const Color(0xFFF59E0B);
  final Color secondaryBlue = const Color(0xFF2563EB);
  final Color bgColor = const Color(0xFFF1F5F9);
  final Color textColor = const Color(0xFF0F172A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text("Detail Produk", 
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
        actions: [
          // Tombol Edit di AppBar
          IconButton(
            icon: Icon(Icons.edit_square, color: secondaryBlue, size: 24),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductFormPage(product: product),
                ),
              );
              if (result == true) {
                Navigator.pop(context, true); // Tutup detail dan refresh list
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // Background Glow Decoration
          Positioned(top: -100, right: -50, child: _buildGlow(300, primaryAmber.withOpacity(0.05))),
          Positioned(bottom: -100, left: -50, child: _buildGlow(300, secondaryBlue.withOpacity(0.05))),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // HEADER CARD (Nama Produk & Merek)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: primaryAmber.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.inventory_2_rounded, size: 48, color: primaryAmber),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          product.namaProduk,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: textColor),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            product.merek ?? "Tanpa Merek",
                            style: TextStyle(color: secondaryBlue, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // DETAILS CARD
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildDetailItem(
                          icon: Icons.category_rounded,
                          label: "Kategori",
                          value: product.kategori ?? "-",
                        ),
                        const Divider(height: 32),
                        _buildDetailItem(
                          icon: Icons.payments_rounded,
                          label: "Harga Satuan",
                          value: "Rp ${product.harga ?? 0}",
                          valueColor: primaryAmber,
                        ),
                        const Divider(height: 32),
                        _buildDetailItem(
                          icon: Icons.featured_play_list_rounded,
                          label: "Spesifikasi",
                          value: product.spesifikasi ?? "Tidak ada spesifikasi tambahan",
                          isMultiline: true,
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),

                  // Tombol Kembali
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: secondaryBlue, width: 2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text("KEMBALI KE KATALOG", 
                        style: TextStyle(color: secondaryBlue, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET HELPER: Baris Informasi
  Widget _buildDetailItem({
    required IconData icon, 
    required String label, 
    required String value, 
    Color? valueColor,
    bool isMultiline = false,
  }) {
    return Row(
      crossAxisAlignment: isMultiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: secondaryBlue, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(
                value, 
                style: TextStyle(
                  fontSize: 15, 
                  fontWeight: FontWeight.bold, 
                  color: valueColor ?? textColor,
                  height: 1.4,
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  // WIDGET HELPER: Glow Effect
  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle, 
        color: color, 
        boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 40)]
      ),
    );
  }
}