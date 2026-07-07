import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/user_model.dart';
import '../../../data/providers/admin_provider.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});
  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _roles = ['', 'mahasiswa', 'panitia', 'admin'];
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _tabs.addListener(() {
      if (_tabs.indexIsChanging) _load();
    });
    _load();
  }

  void _load() {
    context.read<AdminProvider>().fetchUsers(
        role: _roles[_tabs.index],
        search: _searchCtrl.text.trim());
  }

  Future<void> _toggleStatus(UserModel u) async {
    final ok = await context.read<AdminProvider>().toggleUserStatus(u.id);
    if (mounted) {
      if (ok) {
        AppUtils.showSuccess(context,
            u.isActive ? 'Akun dinonaktifkan' : 'Akun diaktifkan');
      } else {
        AppUtils.showError(context, 'Gagal mengubah status');
      }
    }
  }

  Future<void> _delete(UserModel u) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus Pengguna',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Hapus akun "${u.name}"? Tindakan ini tidak dapat dibatalkan.',
            style: GoogleFonts.poppins(fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true && mounted) {
      final res = await context.read<AdminProvider>().deleteUser(u.id);
      if (mounted) {
        if (res) {
          AppUtils.showSuccess(context, 'Pengguna dihapus');
        } else {
          AppUtils.showError(context, 'Gagal menghapus pengguna');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kelola Pengguna'),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabs,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          indicatorColor: AppColors.accent,
          labelStyle:
              GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Semua'),
            Tab(text: 'Mahasiswa'),
            Tab(text: 'Panitia'),
            Tab(text: 'Admin'),
          ],
        ),
      ),
      body: Column(children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (_) => _load(),
            decoration: InputDecoration(
              hintText: 'Cari nama, email, NIM...',
              hintStyle:
                  GoogleFonts.poppins(fontSize: 13, color: AppColors.textHint),
              prefixIcon: const Icon(Icons.search_rounded,
                  size: 20, color: AppColors.textHint),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        Expanded(
          child: Consumer<AdminProvider>(
            builder: (_, prov, __) {
              if (prov.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (prov.users.isEmpty) {
                return Center(
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline,
                            size: 64, color: AppColors.textHint),
                        const SizedBox(height: 12),
                        Text('Tidak ada pengguna',
                            style: GoogleFonts.poppins(
                                color: AppColors.textSecondary, fontSize: 14)),
                      ]),
                );
              }
              return RefreshIndicator(
                onRefresh: () async => _load(),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                  itemCount: prov.users.length,
                  itemBuilder: (_, i) {
                    final u = prov.users[i];
                    return _UserCard(
                        user: u,
                        onToggle: () => _toggleStatus(u),
                        onDelete: () => _delete(u));
                  },
                ),
              );
            },
          ),
        ),
      ]),
    );
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }
}

class _UserCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  const _UserCard(
      {required this.user, required this.onToggle, required this.onDelete});

  Color get _roleColor {
    switch (user.role) {
      case 'admin':
        return AppColors.accentDark;
      case 'panitia':
        return AppColors.secondary;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05), blurRadius: 8)
        ],
        border: Border.all(
            color: user.isActive ? Colors.transparent : AppColors.error.withOpacity(0.3)),
      ),
      child: Row(children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: _roleColor.withOpacity(0.15),
          child: Text(
            user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
            style: GoogleFonts.poppins(
                color: _roleColor, fontWeight: FontWeight.w700, fontSize: 18),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Row(children: [
                Expanded(
                    child: Text(user.name,
                        style: GoogleFonts.poppins(
                            fontSize: 14, fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: _roleColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(user.role,
                      style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: _roleColor,
                          fontWeight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 2),
              Text(user.email,
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: AppColors.textSecondary),
                  overflow: TextOverflow.ellipsis),
              if (user.nim != null)
                Text('NIM: ${user.nim}',
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: AppColors.textSecondary)),
              if (!user.isActive)
                Text('⛔ Nonaktif',
                    style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.error,
                        fontWeight: FontWeight.w600)),
            ])),
        Column(children: [
          GestureDetector(
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                  color: user.isActive
                      ? AppColors.warningLight
                      : AppColors.successLight,
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(
                  user.isActive
                      ? Icons.block_rounded
                      : Icons.check_circle_outline,
                  size: 18,
                  color: user.isActive ? AppColors.warning : AppColors.success),
            ),
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                  color: AppColors.errorLight,
                  borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.delete_rounded,
                  size: 18, color: AppColors.error),
            ),
          ),
        ]),
      ]),
    );
  }
}
