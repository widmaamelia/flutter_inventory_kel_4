import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';

class UserFormPage extends StatefulWidget {
  final User? user; // null = tambah baru, ada data = edit
  const UserFormPage({super.key, this.user});

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  String? _selectedRole;
  bool _isLoading = false;

  final List<String> roles = ['admin', 'staff', 'kurir'];

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      _namaCtrl.text = widget.user!.nama;
      _emailCtrl.text = widget.user!.email;
      _selectedRole = widget.user!.role;
    }
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final user = User(
      id: widget.user?.id,
      nama: _namaCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text.isNotEmpty
          ? _passwordCtrl.text.trim()
          : widget.user?.password ?? '',
      role: _selectedRole ?? 'staff',
    );

    try {
      if (widget.user == null) {
        // CREATE
        await ApiService.register(user);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User berhasil ditambahkan")),
        );
      } else {
        // UPDATE
        await ApiService.updateUser(widget.user!.id!, user);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User berhasil diperbarui")),
        );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menyimpan data: $e")),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = widget.user != null;
    const Color primaryAmber = Color(0xFFF59E0B);
    const Color secondaryBlue = Color(0xFF2563EB);
    const Color textColor = Color(0xFF0F172A);
    const Color bgColor = Color(0xFFF8FAFC);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Pengguna" : "Tambah Pengguna"),
        backgroundColor: Colors.white,
        foregroundColor: textColor,
        centerTitle: true,
        elevation: 1,
      ),
      backgroundColor: bgColor,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _namaCtrl,
                decoration: const InputDecoration(
                  labelText: "Nama Lengkap",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Nama tidak boleh kosong" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return "Email tidak boleh kosong";
                  if (!v.contains('@')) return "Format email tidak valid";
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: isEdit
                      ? "Password (isi jika ingin mengganti)"
                      : "Password",
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
                validator: (v) {
                  if (!isEdit && (v == null || v.isEmpty)) {
                    return "Password wajib diisi";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedRole,
                items: roles
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Row(
                          children: [
                            Icon(
                              r == 'admin'
                                  ? Icons.admin_panel_settings
                                  : r == 'staff'
                                      ? Icons.work_outline
                                      : Icons.delivery_dining,
                              color: r == 'admin'
                                  ? secondaryBlue
                                  : r == 'staff'
                                      ? primaryAmber
                                      : Colors.teal,
                            ),
                            const SizedBox(width: 8),
                            Text(r.toUpperCase()),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setState(() => _selectedRole = val),
                decoration: const InputDecoration(
                  labelText: "Role Pengguna",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.manage_accounts_outlined),
                ),
                validator: (v) =>
                    v == null ? "Pilih peran pengguna terlebih dahulu" : null,
              ),
              const SizedBox(height: 30),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      icon: Icon(isEdit ? Icons.save : Icons.person_add),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: secondaryBlue,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      label: Text(
                        isEdit ? "Simpan Perubahan" : "Tambah Pengguna",
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      onPressed: _saveData,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
