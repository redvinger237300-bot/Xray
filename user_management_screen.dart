import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/glass_button.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  List<dynamic> _users = [];
  bool _loading = true;

  // Role yang bisa dibuat berdasarkan role pembuat
  List<String> get _creatableRoles {
    final role = context.read<AuthService>().role;
    switch (role) {
      case 'dev': return ['dev', 'owner', 'admin', 'reseller', 'premium'];
      case 'owner': return ['admin', 'reseller', 'premium'];
      case 'admin': return ['reseller', 'premium'];
      case 'reseller': return ['premium'];
      default: return [];
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/auth/users');
      if (mounted) setState(() => _users = res['users'] ?? []);
    } catch (_) {}
    setState(() => _loading = false);
  }

  void _showCreateUserDialog() {
    final userCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String selectedRole = _creatableRoles.first;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'BUAT USER BARU',
            style: TextStyle(fontFamily: 'Orbitron', color: Color(0xFFCC0000), fontSize: 13),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogField(userCtrl, 'Username'),
              const SizedBox(height: 10),
              _dialogField(passCtrl, 'Password', obscure: true),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0x44CC0000)),
                  color: const Color(0x1AFFFFFF),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedRole,
                    isExpanded: true,
                    dropdownColor: const Color(0xFF1A1A1A),
                    items: _creatableRoles.map((r) => DropdownMenuItem(
                      value: r,
                      child: Text(r.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12)),
                    )).toList(),
                    onChanged: (v) => setS(() => selectedRole = v!),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('BATAL', style: TextStyle(color: Colors.white38))),
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                final res = await ApiService.post('/auth/create-user', {
                  'username': userCtrl.text.trim(),
                  'password': passCtrl.text,
                  'role': selectedRole,
                });
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(res['message'] ?? '', style: const TextStyle(fontFamily: 'Orbitron', fontSize: 11)),
                    backgroundColor: res['success'] == true ? const Color(0xFF006622) : const Color(0xFF8B0000),
                  ));
                }
                _loadUsers();
              },
              child: const Text('BUAT', style: TextStyle(color: Color(0xFFCC0000), fontFamily: 'Orbitron')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dialogField(TextEditingController ctrl, String label, {bool obscure = false}) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white, fontSize: 12),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white38, fontSize: 11),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0x44CC0000)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFCC0000)),
        ),
        filled: true,
        fillColor: const Color(0x1AFFFFFF),
      ),
    );
  }

  Color _roleColor(String role) {
    switch (role) {
      case 'dev': return const Color(0xFFFFD700);
      case 'owner': return const Color(0xFFCC0000);
      case 'admin': return const Color(0xFF0066CC);
      case 'reseller': return const Color(0xFF006622);
      default: return Colors.white38;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFFCC0000), size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('USER MANAGEMENT',
          style: TextStyle(fontFamily: 'Orbitron', color: Color(0xFFCC0000), fontSize: 13, letterSpacing: 1)),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0x44CC0000)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GlassButton(label: 'BUAT USER BARU', icon: Icons.person_add, onTap: _showCreateUserDialog),
            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('USER LIST', style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 2)),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFFCC0000), strokeWidth: 2))
                  : _users.isEmpty
                      ? const Center(child: Text('Belum ada user', style: TextStyle(color: Colors.white38, fontSize: 12)))
                      : ListView.separated(
                          itemCount: _users.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, i) {
                            final u = _users[i];
                            final role = u['role']?.toString() ?? '';
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0x44CC0000)),
                                color: const Color(0x1AFFFFFF),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6),
                                      color: _roleColor(role).withOpacity(0.15),
                                      border: Border.all(color: _roleColor(role).withOpacity(0.5)),
                                    ),
                                    child: Text(role.toUpperCase(), style: TextStyle(color: _roleColor(role), fontSize: 9, letterSpacing: 1)),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      u['username']?.toString() ?? '-',
                                      style: const TextStyle(color: Colors.white, fontFamily: 'Orbitron', fontSize: 12),
                                    ),
                                  ),
                                  // Toggle active
                                  GestureDetector(
                                    onTap: () async {
                                      await ApiService.patch('/auth/toggle-user/${u['id']}', {});
                                      _loadUsers();
                                    },
                                    child: Icon(
                                      u['isActive'] == true ? Icons.toggle_on : Icons.toggle_off,
                                      color: u['isActive'] == true ? const Color(0xFF00CC44) : Colors.white38,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  // Delete
                                  GestureDetector(
                                    onTap: () async {
                                      await ApiService.delete('/auth/delete-user/${u['id']}');
                                      _loadUsers();
                                    },
                                    child: const Icon(Icons.delete_outline, color: Color(0xFFCC0000), size: 18),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
