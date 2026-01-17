import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_inventory_kel_4/models/distribution.dart';
import 'package:flutter_inventory_kel_4/pages/distribution/distribution_detail_page.dart';
import 'package:flutter_inventory_kel_4/services/distribution_service.dart';
import 'package:flutter_inventory_kel_4/services/product_service.dart';
import 'distribution_form_page.dart';

class DistributionListPage extends StatefulWidget {
  final bool isAdmin;
  final bool isKurir;

  const DistributionListPage({
    super.key,
    this.isAdmin = false,
    this.isKurir = false,
  });

  @override
  State<DistributionListPage> createState() => _DistributionListPageState();
}

class _DistributionListPageState extends State<DistributionListPage> {
  late Future<List<Distribution>> futureData;
  Map<int, String> _productNames = {}; 
  bool _loadingProducts = true;

  final Color primaryAmber = const Color(0xFFF59E0B);
  final Color secondaryBlue = const Color(0xFF2563EB);
  final Color bgColor = const Color(0xFFF1F5F9);
  final Color textColor = const Color(0xFF0F172A);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loadingProducts = true);
    try {
      final products = await ProductService.getAllProducts();
      final productMap = {for (var p in products) p.idProduk!: p.namaProduk};

      if (mounted) {
        setState(() {
          _productNames = productMap;
          futureData = DistributionService.getAllDistributions();
          _loadingProducts = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingProducts = false);
      debugPrint("❌ Gagal memuat produk: $e");
    }
  }

  Future<void> deleteItem(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Hapus Distribusi?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Data ini akan dihapus secara permanen dari sistem."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Hapus", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    try {
      await DistributionService.deleteDistribution(id);
      _showMessage("Data berhasil dihapus", true);
      _loadData();
    } catch (e) {
      _showMessage("Gagal menghapus data", false);
    }
  }

  Future<void> updateStatus(Distribution d, String status) async {
    try {
      await DistributionService.updateStatus(d.id!, d, status);
      _showMessage("Status diperbarui: ${status.replaceAll('_', ' ')}", true);
      _loadData();
    } catch (e) {
      _showMessage("Gagal memperbarui status", false);
    }
  }

  void _showMessage(String msg, bool success) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: success ? Colors.blue.shade700 : Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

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
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          "Logistik Distribusi",
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
      ),

      // 🔥 FAB hanya muncul untuk STAFF
      floatingActionButton: (!widget.isAdmin && !widget.isKurir)
          ? FloatingActionButton.extended(
              backgroundColor: primaryAmber,
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DistributionFormPage()),
                );
                if (result == true) _loadData();
              },
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                "Tambah Data",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            )
          : null,

      body: Stack(
        children: [
          Positioned(top: -50, right: -50, child: _buildGlow(200, primaryAmber.withOpacity(0.05))),
          Positioned(bottom: -50, left: -50, child: _buildGlow(200, secondaryBlue.withOpacity(0.05))),

          _loadingProducts
              ? const Center(child: CircularProgressIndicator())
              : FutureBuilder<List<Distribution>>(
                  future: futureData,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text("Terjadi kesalahan: ${snapshot.error}"));
                    }

                    final items = snapshot.data ?? [];
                    if (items.isEmpty) return _buildEmptyState();

                    return RefreshIndicator(
                      onRefresh: _loadData,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                        itemCount: items.length,
                        itemBuilder: (context, i) => _buildDistributionCard(items[i]),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildDistributionCard(Distribution d) {
    final productName = _productNames[d.idProduk] ?? "Produk #${d.idProduk}";

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            // 🔥 SEMUA ROLE BISA TAP DETAIL
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DistributionDetailPage(
                    distribution: d,
                    isStaff: !widget.isAdmin && !widget.isKurir, // 🔥 HANYA STAFF = TRUE
                  ),
                ),
              );

              if (result == true && !widget.isAdmin) {
                _loadData();
              }
            },
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: secondaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(Icons.local_shipping_rounded, color: secondaryBlue, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              productName,
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.location_on_rounded, size: 14, color: primaryAmber),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    d.tujuan,
                                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // ❌ DELETE hanya untuk STAFF
                      if (!widget.isAdmin && !widget.isKurir)
                        IconButton(
                          onPressed: () => deleteItem(d.id!),
                          icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade300),
                        ),
                    ],
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    border: Border(top: BorderSide(color: Colors.grey.shade100)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "TANGGAL KIRIM",
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            formatDate(d.tanggalKirim),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: textColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          _buildStatusBadge(d.statusPengiriman),

                          // ✅ Hanya KURIR bisa ubah status
                          if (widget.isKurir) ...[
                            const SizedBox(width: 8),
                            _buildCourierAction(d),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final color = getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status.replaceAll('_', ' '),
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildCourierAction(Distribution d) {
    return PopupMenuButton<String>(
      onSelected: (value) => updateStatus(d, value),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: secondaryBlue.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.edit_location_alt_rounded, color: secondaryBlue, size: 18),
      ),
      itemBuilder: (context) => [
        _buildPopupItem('DALAM_PERJALAN', 'SEDANG DIKIRIM', Icons.local_shipping, primaryAmber),
        _buildPopupItem('SELESAI', 'SUDAH SAMPAI', Icons.check_circle, Colors.blue),
        _buildPopupItem('DITOLAK', 'DITOLAK/GAGAL', Icons.cancel, Colors.redAccent),
      ],
    );
  }

  PopupMenuItem<String> _buildPopupItem(String val, String txt, IconData icon, Color col) {
    return PopupMenuItem(
      value: val,
      child: Row(
        children: [
          Icon(icon, size: 18, color: col),
          const SizedBox(width: 10),
          Text(txt, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.local_shipping_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            "Belum ada riwayat distribusi",
            style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 40)],
      ),
    );
  }
}
