import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_inventory_kel_4/models/inventory.dart';
import 'inventory_form_page.dart';

class InventoryDetailPage extends StatelessWidget {
  final Inventory inventory;
  const InventoryDetailPage({super.key, required this.inventory});

  // --- PALET WARNA (Sesuai LoginPage) ---
  final Color primaryAmber = const Color(0xFFF59E0B);
  final Color secondaryBlue = const Color(0xFF2563EB);
  final Color bgColor = const Color(0xFFF1F5F9);
  final Color textColor = const Color(0xFF0F172A);

  @override
  Widget build(BuildContext context) {
    bool isLowStock = inventory.jumlahStok <= (inventory.stokMinimum ?? 0);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text("Detail Inventaris", 
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
        actions: [
          // Tombol Edit di Pojok Kanan Atas
          IconButton(
            icon: Icon(Icons.edit_note_rounded, color: secondaryBlue, size: 28),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => InventoryFormPage(inventory: inventory),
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
                  // HEADER CARD (ID Produk)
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
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isLowStock ? Colors.red.shade50 : secondaryBlue.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isLowStock ? Icons.warning_amber_rounded : Icons.inventory_2_rounded,
                            size: 48,
                            color: isLowStock ? Colors.red : secondaryBlue,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Produk ID: ${inventory.idProduk}",
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: textColor),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Inventory Ref: #${inventory.id}",
                          style: TextStyle(color: textColor.withOpacity(0.5), fontWeight: FontWeight.w500),
                        ),
                        if (isLowStock) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(20)),
                            child: const Text("PERINGATAN: STOK KRITIS", 
                              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          )
                        ]
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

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
                          icon: Icons.analytics_outlined,
                          label: "Jumlah Stok",
                          value: "${inventory.jumlahStok} Unit",
                          valueColor: isLowStock ? Colors.red : primaryAmber,
                        ),
                        const Divider(height: 32),
                        _buildDetailItem(
                          icon: Icons.low_priority_rounded,
                          label: "Batas Minimum",
                          value: "${inventory.stokMinimum} Unit",
                        ),
                        const Divider(height: 32),
                        _buildDetailItem(
                          icon: Icons.location_on_outlined,
                          label: "Lokasi Gudang",
                          value: inventory.lokasiGudang ?? "Tidak Ditentukan",
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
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
                      child: Text("KEMBALI KE DAFTAR", 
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
    Color? valueColor
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: secondaryBlue, size: 22),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 13)),
            const SizedBox(height: 2),
            Text(value, style: TextStyle(
              fontSize: 16, 
              fontWeight: FontWeight.bold, 
              color: valueColor ?? textColor
            )),
          ],
        )
      ],
    );
  }

  // WIDGET HELPER: Glow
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