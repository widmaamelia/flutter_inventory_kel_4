import 'dart:ui';
import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import 'user_form_page.dart'; // pastikan file ini ada (halaman edit role)

class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  late Future<List<User>> _futureUsers;

  // --- Warna utama aplikasi ---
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
      _futureUsers = ApiService.getUsers();
    });
  }

  Future<void> _deleteUser(int? id) async {
    if (id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Pengguna?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Data pengguna ini akan dihapus secara permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiService.deleteUser(id);
        _showMessage('User berhasil dihapus', true);
        _loadData();
      } catch (e) {
        _showMessage('Gagal hapus user: $e', false);
      }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          'Manajemen Pengguna',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: secondaryBlue),
            onPressed: _loadData,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background Glow Decoration
          Positioned(top: -50, right: -50, child: _buildGlow(200, primaryAmber.withOpacity(0.05))),
          Positioned(bottom: -50, left: -50, child: _buildGlow(200, secondaryBlue.withOpacity(0.05))),

          FutureBuilder<List<User>>(
            future: _futureUsers,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
              }

              final users = snapshot.data ?? [];
              if (users.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline_rounded, size: 80, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text("Belum ada data pengguna",
                          style: TextStyle(color: textColor.withOpacity(0.5))),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async => _loadData(),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                  itemCount: users.length,
                  itemBuilder: (_, i) {
                    final u = users[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: _getRoleColor(u.role).withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              u.nama.isNotEmpty ? u.nama[0].toUpperCase() : '?',
                              style: TextStyle(
                                color: _getRoleColor(u.role),
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          u.nama,
                          style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(u.email,
                                style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                            const SizedBox(height: 6),
                            _buildRoleBadge(u.role),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit_rounded, color: secondaryBlue),
                              tooltip: 'Edit Role',
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => UserFormPage(user: u),
                                  ),
                                );
                                if (result == true) _loadData();
                              },
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade300),
                              tooltip: 'Hapus User',
                              onPressed: () => _deleteUser(u.id),
                            ),
                          ],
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

  // Helper: Warna berdasarkan Role
  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return secondaryBlue;
      case 'staff':
        return primaryAmber;
      case 'kurir':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  // Helper: Widget Badge Role
  Widget _buildRoleBadge(String role) {
    Color color = _getRoleColor(role);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        role.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // Helper: Glow Background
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
