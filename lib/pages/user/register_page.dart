import 'dart:ui';
import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final namaController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  String role = 'staff';
  bool loading = false;
  bool _obscurePassword = true;

  // --- PALET WARNA (Sama dengan LoginPage) ---
  final Color primaryAmber = const Color(0xFFF59E0B);
  final Color secondaryBlue = const Color(0xFF2563EB);
  final Color bgColor = const Color(0xFFF1F5F9);
  final Color textColor = const Color(0xFF0F172A);

  void register() async {
    if (namaController.text.isEmpty || emailController.text.isEmpty || passwordController.text.isEmpty) {
      _showMessage("Semua field wajib diisi!", false);
      return;
    }

    setState(() => loading = true);
    try {
      User newUser = User(
        nama: namaController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        role: role,
      );
      await ApiService.register(newUser);
      _showMessage('Registrasi berhasil! Silakan login.', true);
      Navigator.pop(context);
    } catch (e) {
      _showMessage('Gagal registrasi: $e', false);
    } finally {
      setState(() => loading = false);
    }
  }

  void _showMessage(String msg, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: success ? secondaryBlue : Colors.redAccent,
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
      // Menggunakan Stack untuk dekorasi background agar senada dengan Login
      body: Stack(
        children: [
          Positioned(top: -100, left: -50, child: _buildGlow(300, secondaryBlue.withOpacity(0.1))),
          Positioned(bottom: -100, right: -50, child: _buildGlow(300, primaryAmber.withOpacity(0.1))),
          
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  children: [
                    // Header Back Button & Title
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
                        ),
                        const Text(
                          "Buat Akun",
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    // KARTU FORM PUTIH
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Field Nama
                          _buildLabel("Nama Lengkap"),
                          _buildTextField(
                            controller: namaController,
                            hint: "Masukkan nama Anda",
                            icon: Icons.person_outline_rounded,
                          ),
                          const SizedBox(height: 20),

                          // Field Email
                          _buildLabel("Email"),
                          _buildTextField(
                            controller: emailController,
                            hint: "Masukkan email",
                            icon: Icons.email_outlined,
                          ),
                          const SizedBox(height: 20),

                          // Field Password
                          _buildLabel("Password"),
                          _buildTextField(
                            controller: passwordController,
                            hint: "Buat password",
                            icon: Icons.lock_outline_rounded,
                            isPassword: true,
                          ),
                          const SizedBox(height: 20),

                          // Field Role (Dropdown)
                          _buildLabel("Role Pengguna"),
                          _buildDropdownField(),
                          const SizedBox(height: 32),

                          // Tombol Daftar
                          SizedBox(
                            width: double.infinity,
                            height: 58,
                            child: ElevatedButton(
                              onPressed: loading ? null : register,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: secondaryBlue,
                                foregroundColor: Colors.white,
                                elevation: 4,
                                shadowColor: secondaryBlue.withOpacity(0.4),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: loading
                                  ? const SizedBox(
                                      height: 24, width: 24,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                    )
                                  : const Text(
                                      "DAFTAR SEKARANG",
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Back to Login Link
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(text: "Sudah punya akun? ", style: TextStyle(color: textColor.withOpacity(0.6))),
                            TextSpan(text: "Login di sini", style: TextStyle(color: primaryAmber, fontWeight: FontWeight.bold)),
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

  // WIDGET HELPER: LABEL
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 14),
      ),
    );
  }

  // WIDGET HELPER: TEXT FIELD (Sama dengan Login agar Konsisten)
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
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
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
                  ),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: primaryAmber, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        ),
      ),
    );
  }

  // WIDGET HELPER: DROPDOWN
  Widget _buildDropdownField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonFormField<String>(
        value: role,
        icon: Icon(Icons.keyboard_arrow_down_rounded, color: secondaryBlue),
        dropdownColor: Colors.white,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.admin_panel_settings_outlined, color: secondaryBlue),
          filled: true,
          fillColor: Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: primaryAmber, width: 2),
          ),
        ),
        items: ['admin', 'staff', 'kurir']
            .map((r) => DropdownMenuItem(
                  value: r,
                  child: Text(r.toUpperCase(), style: const TextStyle(fontSize: 14)),
                ))
            .toList(),
        onChanged: (v) => setState(() => role = v!),
      ),
    );
  }

  // WIDGET HELPER: GLOW BACKGROUND
  Widget _buildGlow(double size, Color color) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color, boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 50)]),
    );
  }

  @override
  void dispose() {
    namaController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}