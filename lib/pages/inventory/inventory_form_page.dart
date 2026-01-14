import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_inventory_kel_4/models/inventory.dart';
import 'package:flutter_inventory_kel_4/models/product.dart';
import 'package:flutter_inventory_kel_4/services/inventory_service.dart';
import 'package:flutter_inventory_kel_4/services/product_service.dart';

class InventoryFormPage extends StatefulWidget {
  final Inventory? inventory;
  const InventoryFormPage({super.key, this.inventory});

  @override
  State<InventoryFormPage> createState() => _InventoryFormPageState();
}

class _InventoryFormPageState extends State<InventoryFormPage> {
  final _formKey = GlobalKey<FormState>();
  final jumlahStokCtrl = TextEditingController();
  final stokMinimumCtrl = TextEditingController();
  final lokasiGudangCtrl = TextEditingController();

  List<Product> _products = [];
  Product? _selectedProduct;
  bool _isLoading = false;

  // --- PALET WARNA (Sesuai LoginPage) ---
  final Color primaryAmber = const Color(0xFFF59E0B);
  final Color secondaryBlue = const Color(0xFF2563EB);
  final Color bgColor = const Color(0xFFF1F5F9);
  final Color textColor = const Color(0xFF0F172A);

  @override
  void initState() {
    super.initState();
    _fetchProducts();

    if (widget.inventory != null) {
      jumlahStokCtrl.text = widget.inventory!.jumlahStok.toString();
      stokMinimumCtrl.text = widget.inventory!.stokMinimum.toString();
      lokasiGudangCtrl.text = widget.inventory!.lokasiGudang ?? '';
    }
  }

  Future<void> _fetchProducts() async {
    setState(() => _isLoading = true);
    try {
      final products = await ProductService.getAllProducts();
      if (mounted) {
        setState(() {
          _products = products;
          if (widget.inventory != null) {
            _selectedProduct = products.firstWhere(
              (p) => p.idProduk == widget.inventory!.idProduk,
              orElse: () => products.first,
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        _showMessage("Gagal memuat produk: $e", false);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> saveData() async {
    if (!_formKey.currentState!.validate() || _selectedProduct == null) {
      _showMessage("Lengkapi formulir terlebih dahulu", false);
      return;
    }

    setState(() => _isLoading = true);

    final inv = Inventory(
      idProduk: _selectedProduct!.idProduk!,
      jumlahStok: int.parse(jumlahStokCtrl.text),
      stokMinimum: int.parse(stokMinimumCtrl.text),
      lokasiGudang: lokasiGudangCtrl.text,
    );

    try {
      if (widget.inventory == null) {
        await InventoryService.createInventory(inv);
        _showMessage("Data berhasil ditambahkan", true);
      } else {
        await InventoryService.updateInventory(widget.inventory!.id!, inv);
        _showMessage("Data berhasil diupdate", true);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      _showMessage("Gagal menyimpan data", false);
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
    final isEdit = widget.inventory != null;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(isEdit ? "Edit Stok" : "Tambah Stok", 
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: Stack(
        children: [
          // Background Glow
          Positioned(top: -100, right: -50, child: _buildGlow(300, primaryAmber.withOpacity(0.05))),
          Positioned(bottom: -100, left: -50, child: _buildGlow(300, secondaryBlue.withOpacity(0.05))),

          _isLoading && _products.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // KARTU FORM UTAMA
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
                                _buildLabel("Pilih Produk"),
                                _buildDropdown(),
                                const SizedBox(height: 20),
                                
                                _buildLabel("Jumlah Stok"),
                                _buildTextField(
                                  controller: jumlahStokCtrl,
                                  hint: "Masukkan jumlah stok",
                                  icon: Icons.add_box_outlined,
                                  isNumber: true,
                                ),
                                const SizedBox(height: 20),

                                _buildLabel("Stok Minimum"),
                                _buildTextField(
                                  controller: stokMinimumCtrl,
                                  hint: "Masukkan batas minimum",
                                  icon: Icons.warning_amber_rounded,
                                  isNumber: true,
                                ),
                                const SizedBox(height: 20),

                                _buildLabel("Lokasi Gudang"),
                                _buildTextField(
                                  controller: lokasiGudangCtrl,
                                  hint: "Contoh: Rak B-12",
                                  icon: Icons.map_outlined,
                                ),
                                const SizedBox(height: 32),

                                // Tombol Simpan
                                SizedBox(
                                  width: double.infinity,
                                  height: 55,
                                  child: ElevatedButton(
                                    onPressed: _isLoading ? null : saveData,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryAmber,
                                      foregroundColor: Colors.white,
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    child: _isLoading
                                        ? const CircularProgressIndicator(color: Colors.white)
                                        : Text(isEdit ? "SIMPAN PERUBAHAN" : "TAMBAH DATA", 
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

  // WIDGET HELPER: Label
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
    );
  }

  // WIDGET HELPER: Dropdown
  Widget _buildDropdown() {
    return DropdownButtonFormField<Product>(
      value: _selectedProduct,
      decoration: _inputDecoration("Pilih Produk", Icons.shopping_bag_outlined),
      items: _products.map((p) => DropdownMenuItem(
        value: p,
        child: Text(p.namaProduk, style: const TextStyle(fontSize: 14)),
      )).toList(),
      onChanged: (val) => setState(() => _selectedProduct = val),
      validator: (val) => val == null ? "Wajib pilih produk" : null,
    );
  }

  // WIDGET HELPER: TextField
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isNumber = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: _inputDecoration(hint, icon),
      validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
    );
  }

  // Reusable Input Style
  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: secondaryBlue, size: 22),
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
    jumlahStokCtrl.dispose();
    stokMinimumCtrl.dispose();
    lokasiGudangCtrl.dispose();
    super.dispose();
  }
}