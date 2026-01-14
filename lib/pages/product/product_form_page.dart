import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_inventory_kel_4/models/product.dart';
import 'package:flutter_inventory_kel_4/services/product_service.dart';

class ProductFormPage extends StatefulWidget {
  final Product? product;
  const ProductFormPage({super.key, this.product});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final namaCtrl = TextEditingController();
  final kategoriCtrl = TextEditingController();
  final merekCtrl = TextEditingController();
  final hargaCtrl = TextEditingController();
  final spesifikasiCtrl = TextEditingController();
  bool _isLoading = false;

  // --- PALET WARNA (Sesuai LoginPage) ---
  final Color primaryAmber = const Color(0xFFF59E0B);
  final Color secondaryBlue = const Color(0xFF2563EB);
  final Color bgColor = const Color(0xFFF1F5F9);
  final Color textColor = const Color(0xFF0F172A);

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      namaCtrl.text = widget.product!.namaProduk;
      kategoriCtrl.text = widget.product!.kategori ?? '';
      merekCtrl.text = widget.product!.merek ?? '';
      hargaCtrl.text = widget.product!.harga?.toString() ?? '';
      spesifikasiCtrl.text = widget.product!.spesifikasi ?? '';
    }
  }

  void saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final product = Product(
      namaProduk: namaCtrl.text,
      kategori: kategoriCtrl.text,
      merek: merekCtrl.text,
      harga: double.tryParse(hargaCtrl.text),
      spesifikasi: spesifikasiCtrl.text,
    );

    try {
      if (widget.product == null) {
        await ProductService.createProduct(product);
        _showMessage("Produk berhasil ditambahkan", true);
      } else {
        await ProductService.updateProduct(widget.product!.idProduk!, product);
        _showMessage("Produk berhasil diperbarui", true);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      _showMessage("Gagal menyimpan produk: $e", false);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String msg, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: success ? Colors.blue.shade700 : Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(isEdit ? "Edit Produk" : "Tambah Produk Baru", 
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: Stack(
        children: [
          // Background Glow Decoration
          Positioned(top: -100, right: -50, child: _buildGlow(300, primaryAmber.withOpacity(0.05))),
          Positioned(bottom: -100, left: -50, child: _buildGlow(300, secondaryBlue.withOpacity(0.05))),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // FORM CARD
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("Nama Produk"),
                          _buildTextField(
                            controller: namaCtrl,
                            hint: "Masukkan nama barang",
                            icon: Icons.inventory_rounded,
                            validator: (v) => v!.isEmpty ? "Nama produk wajib diisi" : null,
                          ),
                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel("Kategori"),
                                    _buildTextField(
                                      controller: kategoriCtrl,
                                      hint: "Contoh: Elektronik",
                                      icon: Icons.category_outlined,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel("Merek"),
                                    _buildTextField(
                                      controller: merekCtrl,
                                      hint: "Contoh: Samsung",
                                      icon: Icons.branding_watermark_outlined,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          _buildLabel("Harga Satuan (Rp)"),
                          _buildTextField(
                            controller: hargaCtrl,
                            hint: "Contoh: 150000",
                            icon: Icons.payments_outlined,
                            isNumber: true,
                          ),
                          const SizedBox(height: 16),

                          _buildLabel("Spesifikasi Singkat"),
                          _buildTextField(
                            controller: spesifikasiCtrl,
                            hint: "Masukkan detail atau spesifikasi produk...",
                            icon: Icons.description_outlined,
                            maxLines: 3,
                          ),
                          const SizedBox(height: 32),

                          // Tombol Simpan
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : saveProduct,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryAmber,
                                foregroundColor: Colors.white,
                                elevation: 2,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: _isLoading
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : Text(isEdit ? "SIMPAN PERUBAHAN" : "TAMBAH PRODUK", 
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET HELPER: Label Input
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }

  // WIDGET HELPER: TextField Kustom
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isNumber = false,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: TextStyle(color: textColor, fontWeight: FontWeight.w600, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.normal),
        prefixIcon: Icon(icon, color: secondaryBlue, size: 20),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryAmber, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color, boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 40)]),
    );
  }

  @override
  void dispose() {
    namaCtrl.dispose();
    kategoriCtrl.dispose();
    merekCtrl.dispose();
    hargaCtrl.dispose();
    spesifikasiCtrl.dispose();
    super.dispose();
  }
}