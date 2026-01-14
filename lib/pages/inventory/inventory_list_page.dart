import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_inventory_kel_4/models/inventory.dart';
import 'package:flutter_inventory_kel_4/services/inventory_service.dart';
import 'package:flutter_inventory_kel_4/services/product_service.dart';
import 'inventory_form_page.dart';

class InventoryListPage extends StatefulWidget {
  const InventoryListPage({super.key});

  @override
  State<InventoryListPage> createState() => _InventoryListPageState();
}

class _InventoryListPageState extends State<InventoryListPage> {
  late Future<List<Inventory>> _futureInventory;
  Map<int, String> _productNames = {}; 

  // --- PALET WARNA (Sesuai LoginPage Anda) ---
  final Color primaryAmber = const Color(0xFFF59E0B); 
  final Color secondaryBlue = const Color(0xFF2563EB); 
  final Color bgColor = const Color(0xFFF1F5F9);      
  final Color textColor = const Color(0xFF0F172A);    

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _futureInventory = InventoryService.getAllInventory();
    });
    _fetchProductNames();
  }

  Future<void> _fetchProductNames() async {
    try {
      final products = await ProductService.getAllProducts();
      if (mounted) {
        setState(() {
          _productNames = {for (var p in products) p.idProduk!: p.namaProduk};
        });
      }
    } catch (e) {
      debugPrint("Gagal memuat nama produk: $e");
    }
  }

  Future<void> _deleteItem(int id) async {
    try {
      await InventoryService.deleteInventory(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Data berhasil dihapus", style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.blue.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal menghapus data"), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text("Daftar Inventory", 
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 20)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const InventoryFormPage()),
          );
          if (result == true) _loadData();
        },
        backgroundColor: primaryAmber,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      body: Stack(
        children: [
          // Background Glow (Konsisten dengan LoginPage)
          Positioned(top: -50, right: -50, child: _buildGlow(200, primaryAmber.withOpacity(0.1))),
          Positioned(bottom: -50, left: -50, child: _buildGlow(200, secondaryBlue.withOpacity(0.1))),

          FutureBuilder<List<Inventory>>(
            future: _futureInventory,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}", style: TextStyle(color: textColor)));
              }

              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 64, color: textColor.withOpacity(0.2)),
                      const SizedBox(height: 16),
                      Text("Belum ada data inventory", style: TextStyle(color: textColor.withOpacity(0.5))),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async => _loadData(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final inv = items[i];
                    final productName = _productNames[inv.idProduk] ?? "Produk ID: ${inv.idProduk}";

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: secondaryBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.inventory_2_rounded, color: secondaryBlue),
                        ),
                        title: Text(
                          productName,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            "Stok: ${inv.jumlahStok} (Min: ${inv.stokMinimum})\nLokasi: ${inv.lokasiGudang ?? '-'}",
                            style: TextStyle(color: textColor.withOpacity(0.6), height: 1.4),
                          ),
                        ),
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => InventoryFormPage(inventory: inv)),
                          );
                          if (result == true) _loadData();
                        },
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                          onPressed: () => _deleteItem(inv.id!),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Helper Background Glow
  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle, 
        color: color, 
        boxShadow: [BoxShadow(color: color, blurRadius: 80, spreadRadius: 40)]
      ),
    );
  }
}