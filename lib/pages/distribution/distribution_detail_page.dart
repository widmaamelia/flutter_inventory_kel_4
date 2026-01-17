import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_inventory_kel_4/models/distribution.dart';
import 'package:flutter_inventory_kel_4/services/product_service.dart';
import 'distribution_form_page.dart';

class DistributionDetailPage extends StatefulWidget {
  final Distribution distribution;
  final bool isStaff; // 🔥 KUNCI ROLE (true = STAFF)

  const DistributionDetailPage({
    super.key,
    required this.distribution,
    this.isStaff = false, // default bukan staff (Admin/Kurir)
  });

  @override
  State<DistributionDetailPage> createState() => _DistributionDetailPageState();
}

class _DistributionDetailPageState extends State<DistributionDetailPage> {
  // --- PALET WARNA (SAMA DENGAN INVENTORY DETAIL) ---
  final Color primaryAmber = const Color(0xFFF59E0B);
  final Color secondaryBlue = const Color(0xFF2563EB);
  final Color bgColor = const Color(0xFFF1F5F9);
  final Color textColor = const Color(0xFF0F172A);

  String _productName = "Memuat produk...";
  bool _loadingProduct = true;

  @override
  void initState() {
    super.initState();
    _loadProductName();
  }

  Future<void> _loadProductName() async {
    try {
      final product =
          await ProductService.getProductById(widget.distribution.idProduk);

      if (mounted) {
        setState(() {
          _productName = product?.namaProduk ?? "Produk Tidak Ditemukan";
          _loadingProduct = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _productName = "Produk Tidak Ditemukan";
          _loadingProduct = false;
        });
      }
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) return "-";
    return "${date.day}/${date.month}/${date.year}";
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'SELESAI':
        return Colors.blue.shade600;
      case 'DALAM_PERJALAN':
        return primaryAmber;
      case 'DITOLAK':
        return Colors.redAccent;
      default:
        return Colors.grey.shade500;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor =
        getStatusColor(widget.distribution.statusPengiriman);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          "Detail Distribusi",
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),

        // 🔥 TOMBOL EDIT HANYA UNTUK STAFF
        actions: !widget.isStaff
            ? []
            : [
                IconButton(
                  icon: Icon(Icons.edit_note_rounded,
                      color: secondaryBlue, size: 28),
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DistributionFormPage(
                            distribution: widget.distribution),
                      ),
                    );
                    if (result == true) {
                      Navigator.pop(context, true);
                    }
                  },
                ),
                const SizedBox(width: 8),
              ],
      ),
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -50,
            child: _buildGlow(300, primaryAmber.withOpacity(0.05)),
          ),
          Positioned(
            bottom: -100,
            left: -50,
            child: _buildGlow(300, secondaryBlue.withOpacity(0.05)),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // ===== HEADER CARD =====
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.local_shipping_rounded,
                            size: 48,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // 🔥 DI SINI SUDAH NAMA PRODUK (BUKAN ID)
                        _loadingProduct
                            ? const CircularProgressIndicator()
                            : Text(
                                _productName,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: textColor,
                                ),
                              ),

                        const SizedBox(height: 4),
                        Text(
                          "Distribusi Ref: #${widget.distribution.id}",
                          style: TextStyle(
                            color: textColor.withOpacity(0.5),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            widget.distribution.statusPengiriman
                                .replaceAll('_', ' '),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ===== DETAILS CARD =====
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildDetailItem(
                          icon: Icons.inventory_2_outlined,
                          label: "Nama Produk",
                          value: _loadingProduct
                              ? "Memuat..."
                              : _productName,
                        ),
                        const Divider(height: 32),
                        _buildDetailItem(
                          icon: Icons.format_list_numbered_rounded,
                          label: "Jumlah Pengiriman",
                          value:
                              "${widget.distribution.jumlahKirim} Unit",
                        ),
                        const Divider(height: 32),
                        _buildDetailItem(
                          icon: Icons.location_on_outlined,
                          label: "Tujuan Pengiriman",
                          value: widget.distribution.tujuan,
                        ),
                        const Divider(height: 32),
                        _buildDetailItem(
                          icon: Icons.calendar_today_rounded,
                          label: "Tanggal Pengiriman",
                          value: formatDate(
                              widget.distribution.tanggalKirim),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ===== TOMBOL KEMBALI =====
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side:
                            BorderSide(color: secondaryBlue, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        "KEMBALI KE DAFTAR",
                        style: TextStyle(
                          color: secondaryBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: secondaryBlue, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: textColor.withOpacity(0.5),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
        )
      ],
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
            spreadRadius: 40,
          )
        ],
      ),
    );
  }
}
