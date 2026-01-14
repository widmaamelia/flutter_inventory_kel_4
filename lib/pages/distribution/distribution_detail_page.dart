import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_inventory_kel_4/models/distribution.dart';
import 'distribution_form_page.dart';

class DistributionDetailPage extends StatelessWidget {
  final Distribution distribution;
  const DistributionDetailPage({super.key, required this.distribution});

  // --- PALET WARNA (Sesuai LoginPage) ---
  final Color primaryAmber = const Color(0xFFF59E0B);
  final Color secondaryBlue = const Color(0xFF2563EB);
  final Color bgColor = const Color(0xFFF1F5F9);
  final Color textColor = const Color(0xFF0F172A);

  String formatDate(DateTime? date) {
    if (date == null) return "-";
    return "${date.day}/${date.month}/${date.year}";
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'SELESAI': return Colors.blue.shade600;
      case 'DALAM_PERJALAN': return primaryAmber;
      case 'DITOLAK': return Colors.redAccent;
      default: return Colors.grey.shade500;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = getStatusColor(distribution.statusPengiriman);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text("Detail Distribusi", 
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
              child: Column(
                children: [
                  // HEADER CARD (Status & Icon)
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
                            color: statusColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.local_shipping_rounded, size: 48, color: statusColor),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          distribution.statusPengiriman.replaceAll('_', ' '),
                          style: TextStyle(
                            fontSize: 20, 
                            fontWeight: FontWeight.w900, 
                            color: statusColor,
                            letterSpacing: 1.2
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "ID Pengiriman: #${distribution.id ?? 'N/A'}",
                          style: TextStyle(color: textColor.withOpacity(0.4), fontWeight: FontWeight.w500),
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
                          icon: Icons.inventory_2_outlined,
                          label: "ID Produk",
                          value: "Produk #${distribution.idProduk}",
                        ),
                        const Divider(height: 32),
                        _buildDetailItem(
                          icon: Icons.format_list_numbered_rounded,
                          label: "Jumlah Pengiriman",
                          value: "${distribution.jumlahKirim} Unit",
                        ),
                        const Divider(height: 32),
                        _buildDetailItem(
                          icon: Icons.location_on_outlined,
                          label: "Tujuan Pengiriman",
                          value: distribution.tujuan,
                        ),
                        const Divider(height: 32),
                        _buildDetailItem(
                          icon: Icons.calendar_today_rounded,
                          label: "Tanggal Pengiriman",
                          value: formatDate(distribution.tanggalKirim),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ACTION BUTTONS
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 55,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DistributionFormPage(distribution: distribution),
                                ),
                              );
                              if (result == true) Navigator.pop(context, true);
                            },
                            icon: const Icon(Icons.edit_rounded, color: Colors.white),
                            label: const Text("EDIT DATA", style: TextStyle(fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: secondaryBlue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text("Kembali ke Daftar", style: TextStyle(color: textColor.withOpacity(0.5), fontWeight: FontWeight.bold)),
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
  Widget _buildDetailItem({required IconData icon, required String label, required String value}) {
    return Row(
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
              Text(label, style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 12, fontWeight: FontWeight.w500)),
              const SizedBox(height: 2),
              Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textColor)),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color, boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 40)]),
    );
  }
}