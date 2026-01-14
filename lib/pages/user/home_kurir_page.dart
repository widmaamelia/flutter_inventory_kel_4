import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_inventory_kel_4/pages/user/login_page.dart';
import '../../models/user.dart';
import '../distribution/distribution_list_page.dart';

class HomeKurirPage extends StatefulWidget {
  final User user;
  const HomeKurirPage({super.key, required this.user});

  @override
  State<HomeKurirPage> createState() => _HomeKurirPageState();
}

class _HomeKurirPageState extends State<HomeKurirPage> {
  int _currentIndex = 0;
  
  // --- PALET WARNA INVENTORY MASTER ---
  final Color primaryAmber = const Color(0xFFF59E0B); // Amber
  final Color secondaryBlue = const Color(0xFF2563EB); // Royal Blue
  final Color bgColor = const Color(0xFFF1F5F9);      // Slate Light
  final Color textColor = const Color(0xFF0F172A);    // Deep Slate

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const DistributionListPage(isKurir: true), // Halaman List Pengiriman
      _buildProfilePage(),
    ];
  }

  // --- HALAMAN PROFIL (DESIGN PREMIUM & TEGAS) ---
  Widget _buildProfilePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 10),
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
                // Avatar dengan Border Amber (Warna Kurir)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: primaryAmber, width: 3),
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: bgColor,
                    child: Icon(Icons.delivery_dining_rounded, size: 55, color: secondaryBlue),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.user.nama,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: textColor,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: primaryAmber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'OFFICIAL COURIER',
                    style: TextStyle(
                      color: primaryAmber,
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                
                _buildInfoTile(Icons.mail_outline_rounded, "Email Kurir", widget.user.email),
                const Divider(height: 32),
                _buildInfoTile(Icons.local_shipping_outlined, "Status Kerja", "Aktif / On Delivery"),
                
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
                      side: const BorderSide(color: Colors.redAccent, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () => _showLogoutDialog(),
                    icon: const Icon(Icons.power_settings_new_rounded),
                    label: const Text('LOGOUT DARI SISTEM', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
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
          decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: secondaryBlue, size: 22),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: Colors.grey.shade400, fontSize: 11, fontWeight: FontWeight.bold)),
            Text(value, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 15)),
          ],
        )
      ],
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text("Konfirmasi Logout", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Apakah Anda yakin ingin menyelesaikan sesi pengiriman hari ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          TextButton(
            onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage())),
            child: const Text("Ya, Keluar", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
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
          // Dekorasi Background Glow (Konsisten dengan Login)
          Positioned(top: -50, right: -50, child: _buildGlow(200, primaryAmber.withOpacity(0.1))),
          Positioned(bottom: 100, left: -50, child: _buildGlow(250, secondaryBlue.withOpacity(0.05))),

          Column(
            children: [
              // HEADER KURIR DIPERTEGAS
              Container(
                padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 25),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(bottomLeft: Radius.circular(35), bottomRight: Radius.circular(35)),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("SISTEM PENGIRIMAN", style: TextStyle(color: primaryAmber, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.5)),
                        Text(widget.user.nama, style: TextStyle(color: textColor, fontSize: 24, fontWeight: FontWeight.w900)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: primaryAmber.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
                      child: Icon(Icons.local_shipping_rounded, color: primaryAmber),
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

      // --- BOTTOM NAVIGATION BAR DIPERTEGAS (FLOATING ISLAND STYLE) ---
      bottomNavigationBar: Container(
        padding: const EdgeInsets.only(bottom: 24, left: 24, right: 24), // Melayang di atas background
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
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
              selectedItemColor: primaryAmber,
              unselectedItemColor: Colors.grey.shade400,
              showUnselectedLabels: false,
              selectedFontSize: 12,
              type: BottomNavigationBarType.fixed,
              onTap: (index) => setState(() => _currentIndex = index),
              items: [
                _buildNavItem(Icons.local_shipping_rounded, 'Tugas Kirim', 0),
                _buildNavItem(Icons.person_pin_rounded, 'Profil Kurir', 1),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper untuk navigasi bawah dengan feedback visual
  BottomNavigationBarItem _buildNavItem(IconData icon, String label, int index) {
    bool isActive = _currentIndex == index;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isActive ? primaryAmber.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(icon, size: 28),
      ),
      label: label,
    );
  }

  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color, boxShadow: [BoxShadow(color: color, blurRadius: 80, spreadRadius: 40)]),
    );
  }
}