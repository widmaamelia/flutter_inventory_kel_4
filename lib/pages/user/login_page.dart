import 'dart:ui';
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/user.dart';
import 'home_admin_page.dart';
import 'home_staff_page.dart';
import 'home_kurir_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;

  // --- PALET WARNA INVENTORY TERANG & TEGAS ---
  final Color primaryAmber = const Color(0xFFF59E0B); // Amber (Logistik/Inventory)
  final Color secondaryBlue = const Color(0xFF2563EB); // Royal Blue (Aksen Terang)
  final Color bgColor = const Color(0xFFF1F5F9);      // Slate Light (Background)
  final Color textColor = const Color(0xFF0F172A);    // Slate Dark (Teks)

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showMessage("Email dan password wajib diisi!", false);
      return;
    }

    setState(() => _loading = true);
    try {
      User user = await ApiService.login(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );

      _showMessage('Akses Berhasil. Halo ${user.nama}!', true);

      final pages = {
        'admin': HomeAdminPage(user: user),
        'staff': HomeStaffPage(user: user),
        'kurir': HomeKurirPage(user: user),
      };

      final nextPage = pages[user.role];
      if (nextPage == null) {
        _showMessage('Role tidak dikenali!', false);
        return;
      }

      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => nextPage));
    } catch (e) {
      _showMessage('Login Gagal. Periksa kembali email dan password.', false);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showMessage(String msg, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: success ? Colors.blue.shade700 : Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Background Glow Decoration
          Positioned(top: -100, right: -50, child: _buildGlow(300, primaryAmber.withOpacity(0.1))),
          Positioned(bottom: -100, left: -50, child: _buildGlow(300, secondaryBlue.withOpacity(0.1))),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    // LOGO BOX
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))
                        ],
                      ),
                      child: Icon(Icons.inventory_2_rounded, size: 48, color: primaryAmber),
                    ),
                    const SizedBox(height: 24),
                    
                    Text(
                      "Inventory System",
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: textColor, letterSpacing: -1),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Silakan masuk untuk mengelola stok",
                      style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 16),
                    ),
                    const SizedBox(height: 40),

                    // KARTU UTAMA
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 30, offset: const Offset(0, 15)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Label Email
                          const Text("Email", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _emailController,
                            hint: "Masukkan email Anda",
                            icon: Icons.email_outlined,
                          ),
                          const SizedBox(height: 20),
                          
                          // Label Password
                          const Text("Password", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _passwordController,
                            hint: "Masukkan password",
                            icon: Icons.lock_outline_rounded,
                            isPassword: true,
                          ),
                          const SizedBox(height: 32),

                          // Tombol Login
                          SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryAmber,
                                foregroundColor: Colors.white,
                                elevation: 4,
                                shadowColor: primaryAmber.withOpacity(0.4),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: _loading
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : const Text("MASUK KE SISTEM", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Link Register
                    TextButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterPage())),
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(fontSize: 15),
                          children: [
                            TextSpan(text: "Belum punya akun? ", style: TextStyle(color: textColor.withOpacity(0.6))),
                            TextSpan(text: "Daftar Sekarang", style: TextStyle(color: secondaryBlue, fontWeight: FontWeight.bold)),
                          ],
                        ),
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

  // WIDGET HELPER: INPUT FIELD YANG DIPERJELAS
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        // Menambahkan bayangan halus di dalam kotak agar terlihat lebih dalam/tegas
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? _obscurePassword : false,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.normal, fontSize: 14),
          prefixIcon: Icon(icon, color: secondaryBlue, size: 22),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                    color: Colors.grey.shade400,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          // Border saat tidak diklik (DIPERTEGAS dengan warna abu-abu yang jelas)
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          // Border saat diklik (Menggunakan warna Amber)
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: primaryAmber, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        ),
      ),
    );
  }

  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color, boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 50)]),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}