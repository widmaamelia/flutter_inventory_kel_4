import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_inventory_kel_4/pages/user/login_page.dart';
import '../../models/user.dart';
import '../product/product_list_page.dart';
import '../inventory/inventory_list_page.dart';
import '../distribution/distribution_list_page.dart';

class HomeStaffPage extends StatefulWidget {
  final User user;
  const HomeStaffPage({super.key, required this.user});

  @override
  State<HomeStaffPage> createState() => _HomeStaffPageState();
}

class _HomeStaffPageState extends State<HomeStaffPage> {
  int _currentIndex = 0;

  // --- PALET WARNA INVENTORY MASTER ---
  final Color primaryAmber = const Color(0xFFF59E0B);
  final Color secondaryBlue = const Color(0xFF2563EB);
  final Color bgColor = const Color(0xFFF1F5F9);
  final Color textColor = const Color(0xFF0F172A);

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const InventoryListPage(),
      const ProductListPage(),
      const DistributionListPage(isAdmin: false, isKurir: false), // <-- DISTRIBUSI UNTUK STAFF
      _buildProfilePage(),
    ];
  }

  // --- HALAMAN PROFIL (DESIGN PREMIUM) ---
  Widget _buildProfilePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.grey.shade200, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                // Avatar dengan Glow
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: secondaryBlue, width: 3),
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: bgColor,
                    child: Icon(
                      Icons.engineering_rounded,
                      size: 50,
                      color: secondaryBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.user.nama,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'STAFF GUDANG / WAREHOUSE',
                  style: TextStyle(
                    color: primaryAmber,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 32),

                _buildInfoTile(
                    Icons.mail_outline_rounded,
                    "Email Terdaftar",
                    widget.user.email),
                const Divider(height: 32),
                _buildInfoTile(
                    Icons.verified_user_outlined,
                    "Akses Kontrol",
                    "Inventory, Product & Distribution"),

                const SizedBox(height: 40),

                // Tombol Logout dipertegas
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.redAccent,
                      elevation: 0,
                      side: const BorderSide(
                          color: Colors.redAccent, width: 1.5),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () => _showLogoutDialog(),
                    icon:
                        const Icon(Icons.power_settings_new_rounded),
                    label: const Text(
                      'LOGOUT DARI AKUN',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        )
      ],
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25)),
        title: const Text(
          "Konfirmasi Keluar",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
            "Selesaikan sesi kerja dan keluar dari sistem stok?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (_) => const LoginPage()),
            ),
            child: const Text(
              "Ya, Logout",
              style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Dekorasi Background Glow
          Positioned(
            top: -50,
            right: -50,
            child: _buildGlow(
                200, primaryAmber.withOpacity(0.1)),
          ),

          Column(
            children: [
              // HEADER STAFF
              Container(
                padding: const EdgeInsets.only(
                    top: 60, left: 24, right: 24, bottom: 25),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(35),
                    bottomRight: Radius.circular(35),
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12, blurRadius: 10)
                  ],
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          "DASHBOARD STAFF",
                          style: TextStyle(
                            color: primaryAmber,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          widget.user.nama,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color:
                            secondaryBlue.withOpacity(0.1),
                        borderRadius:
                            BorderRadius.circular(15),
                      ),
                      child: Icon(
                        Icons.analytics_rounded,
                        color: secondaryBlue,
                      ),
                    )
                  ],
                ),
              ),

              Expanded(
                child: IndexedStack(
                  index: _currentIndex,
                  children: _pages,
                ),
              ),
            ],
          ),
        ],
      ),

      // --- NAVIGASI BAWAH (FLOATING STYLE) ---
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(
            bottom: 20, left: 20, right: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              backgroundColor: Colors.white,
              selectedItemColor: secondaryBlue,
              unselectedItemColor:
                  Colors.grey.shade400,
              selectedFontSize: 12,
              unselectedFontSize: 12,
              type:
                  BottomNavigationBarType.fixed,
              onTap: (index) =>
                  setState(() =>
                      _currentIndex = index),
              items: [
                _buildNavItem(
                    Icons.inventory_2_rounded,
                    'Manajemen Stok',
                    0),
                _buildNavItem(
                    Icons.category_rounded,
                    'Daftar Produk',
                    1),
                _buildNavItem(
                    Icons.local_shipping_rounded,
                    'Distribusi',
                    2), // <-- MENU BARU
                _buildNavItem(
                    Icons.person_pin_rounded,
                    'Profil Saya',
                    3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(
      IconData icon, String label, int index) {
    bool isActive = _currentIndex == index;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration:
            const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isActive
              ? secondaryBlue
                  .withOpacity(0.1)
              : Colors.transparent,
          borderRadius:
              BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 26),
      ),
      label: label,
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
              blurRadius: 80,
              spreadRadius: 40)
        ],
      ),
    );
  }
}
