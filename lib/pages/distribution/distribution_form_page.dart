import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_inventory_kel_4/models/distribution.dart';
import 'package:flutter_inventory_kel_4/models/product.dart';
import 'package:flutter_inventory_kel_4/services/distribution_service.dart';
import 'package:flutter_inventory_kel_4/services/product_service.dart';

class DistributionFormPage extends StatefulWidget {
  final Distribution? distribution;
  final bool viewOnly; // 🔥 FLAG BARU

  const DistributionFormPage({
    super.key,
    this.distribution,
    this.viewOnly = false, // default = bisa edit
  });

  @override
  State<DistributionFormPage> createState() => _DistributionFormPageState();
}

class _DistributionFormPageState extends State<DistributionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final jumlahCtrl = TextEditingController();
  final tujuanCtrl = TextEditingController();
  final statusCtrl = TextEditingController();

  List<Product> _products = [];
  Product? _selectedProduct;
  bool _isLoading = false;
  bool _loadingProducts = true;

  final Color primaryAmber = const Color(0xFFF59E0B);
  final Color secondaryBlue = const Color(0xFF2563EB);
  final Color bgColor = const Color(0xFFF1F5F9);
  final Color textColor = const Color(0xFF0F172A);

  @override
  void initState() {
    super.initState();
    _fetchProducts();

    if (widget.distribution != null) {
      jumlahCtrl.text = widget.distribution!.jumlahKirim.toString();
      tujuanCtrl.text = widget.distribution!.tujuan;
      statusCtrl.text = widget.distribution!.statusPengiriman;
    }
  }

  Future<void> _fetchProducts() async {
    try {
      final products = await ProductService.getAllProducts();
      if (mounted) {
        setState(() {
          _products = products;
          _loadingProducts = false;

          if (widget.distribution != null) {
            _selectedProduct = products.firstWhere(
              (p) => p.idProduk == widget.distribution!.idProduk,
              orElse: () => products.isNotEmpty
                  ? products.first
                  : Product(idProduk: 0, namaProduk: '-', merek: ''),
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingProducts = false);
        _showMessage("Gagal memuat produk: $e", false);
      }
    }
  }

  Future<void> saveData() async {
    if (widget.viewOnly) return; // 🔥 Admin tidak bisa save

    if (!_formKey.currentState!.validate() || _selectedProduct == null) {
      _showMessage("Lengkapi formulir terlebih dahulu", false);
      return;
    }

    setState(() => _isLoading = true);

    final data = Distribution(
      idProduk: _selectedProduct!.idProduk!,
      jumlahKirim: int.parse(jumlahCtrl.text),
      tujuan: tujuanCtrl.text,
      statusPengiriman:
          statusCtrl.text.isEmpty ? "DIKIRIM" : statusCtrl.text,
    );

    try {
      if (widget.distribution == null) {
        await DistributionService.createDistribution(data);
        _showMessage("Distribusi berhasil ditambahkan", true);
      } else {
        await DistributionService.updateDistribution(
            widget.distribution!.id!, data);
        _showMessage("Distribusi berhasil diperbarui", true);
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
        backgroundColor:
            success ? Colors.blue.shade700 : Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.distribution != null;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          widget.viewOnly
              ? "Detail Distribusi"
              : (isEdit ? "Edit Distribusi" : "Tambah Distribusi"),
          style:
              TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: Stack(
        children: [
          Positioned(
              top: -100,
              right: -50,
              child:
                  _buildGlow(300, primaryAmber.withOpacity(0.05))),
          Positioned(
              bottom: -100,
              left: -50,
              child:
                  _buildGlow(300, secondaryBlue.withOpacity(0.05))),

          _isLoading && _loadingProducts
              ? const Center(child: CircularProgressIndicator())
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding:
                                const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius:
                                  BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black
                                        .withOpacity(0.05),
                                    blurRadius: 20,
                                    offset:
                                        const Offset(0, 10)),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                _buildLabel(
                                    "Produk Yang Dikirim"),
                                _buildDropdown(),
                                const SizedBox(height: 20),

                                _buildLabel(
                                    "Jumlah Pengiriman"),
                                _buildTextField(
                                  controller: jumlahCtrl,
                                  hint: "Contoh: 50",
                                  icon: Icons
                                      .add_box_outlined,
                                  isNumber: true,
                                ),
                                const SizedBox(height: 20),

                                _buildLabel(
                                    "Tujuan Lokasi"),
                                _buildTextField(
                                  controller: tujuanCtrl,
                                  hint:
                                      "Masukkan alamat tujuan",
                                  icon:
                                      Icons.map_outlined,
                                ),
                                const SizedBox(height: 20),

                                _buildLabel(
                                    "Status (Opsional)"),
                                _buildTextField(
                                  controller: statusCtrl,
                                  hint:
                                      "DIKIRIM / SELESAI / DITOLAK",
                                  icon: Icons
                                      .info_outline_rounded,
                                ),
                                const SizedBox(height: 32),

                                // 🔥 TOMBOL SIMPAN HANYA UNTUK STAFF
                                if (!widget.viewOnly)
                                  SizedBox(
                                    width:
                                        double.infinity,
                                    height: 55,
                                    child:
                                        ElevatedButton.icon(
                                      onPressed:
                                          _isLoading
                                              ? null
                                              : saveData,
                                      icon: Icon(
                                          isEdit
                                              ? Icons
                                                  .save_rounded
                                              : Icons
                                                  .add_circle_outline,
                                          color:
                                              Colors.white),
                                      label: Text(
                                          isEdit
                                              ? "SIMPAN PERUBAHAN"
                                              : "TAMBAH DISTRIBUSI",
                                          style:
                                              const TextStyle(
                                                  fontWeight:
                                                      FontWeight
                                                          .bold,
                                                  fontSize:
                                                      16)),
                                      style:
                                          ElevatedButton
                                              .styleFrom(
                                        backgroundColor:
                                            primaryAmber,
                                        foregroundColor:
                                            Colors.white,
                                        elevation: 2,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius
                                                    .circular(
                                                        12)),
                                      ),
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

  Widget _buildLabel(String text) {
    return Padding(
      padding:
          const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(text,
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14)),
    );
  }

  Widget _buildDropdown() {
    return DropdownButtonFormField<Product>(
      value: _selectedProduct,
      isExpanded: true,
      decoration: _inputDecoration(
          "Pilih Nama Produk",
          Icons.shopping_bag_outlined),
      items: _products
          .map(
            (p) => DropdownMenuItem(
              value: p,
              child: Text(
                  "${p.namaProduk} (${p.merek})",
                  style:
                      const TextStyle(fontSize: 14)),
            ),
          )
          .toList(),
      onChanged: widget.viewOnly
          ? null
          : (val) =>
              setState(() => _selectedProduct = val),
      validator: (val) => val == null
          ? "Pilih produk terlebih dahulu"
          : null,
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isNumber = false,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !widget.viewOnly, // 🔥 DISABLE JIKA ADMIN
      keyboardType:
          isNumber ? TextInputType.number : TextInputType.text,
      decoration: _inputDecoration(hint, icon),
      validator: (v) =>
          v!.isEmpty ? "Bidang ini wajib diisi" : null,
    );
  }

  InputDecoration _inputDecoration(
      String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon:
          Icon(icon, color: secondaryBlue, size: 22),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(12),
        borderSide: BorderSide(
            color: Colors.grey.shade300,
            width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(12),
        borderSide: BorderSide(
            color: primaryAmber, width: 2),
      ),
      contentPadding:
          const EdgeInsets.symmetric(
              horizontal: 16, vertical: 16),
    );
  }

  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(
                color: color,
                blurRadius: 100,
                spreadRadius: 40)
          ]),
    );
  }

  @override
  void dispose() {
    jumlahCtrl.dispose();
    tujuanCtrl.dispose();
    statusCtrl.dispose();
    super.dispose();
  }
}
