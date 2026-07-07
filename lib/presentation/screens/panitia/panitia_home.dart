import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/providers/notification_provider.dart';
import 'panitia_dashboard_screen.dart';
import 'panitia_seminar_screen.dart';
import '../mahasiswa/notification_screen.dart';
import '../mahasiswa/profile_screen.dart';

class PanitiaHome extends StatefulWidget {
  const PanitiaHome({super.key});
  @override
  State<PanitiaHome> createState() => _PanitiaHomeState();
}

class _PanitiaHomeState extends State<PanitiaHome> {
  int _idx = 0;

  final List<Widget> _screens = [
    const PanitiaDashboardScreen(),
    const PanitiaSeminarScreen(),
    const NotificationScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().fetchNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _idx, children: _screens),
      bottomNavigationBar: Consumer<NotificationProvider>(
        builder: (_, notif, __) => Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08),
                blurRadius: 20, offset: const Offset(0, -4))],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _nav(0, Icons.dashboard_rounded, Icons.dashboard_outlined, 'Dashboard'),
                  _nav(1, Icons.event_rounded, Icons.event_outlined, 'Seminar'),
                  _navBadge(2, Icons.notifications_rounded,
                      Icons.notifications_outlined, 'Notif', notif.unreadCount),
                  _nav(3, Icons.person_rounded, Icons.person_outlined, 'Profil'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _nav(int idx, IconData on, IconData off, String label) {
    final active = _idx == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _idx = idx),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppColors.secondary.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(active ? on : off,
                color: active ? AppColors.secondary : AppColors.textHint, size: 24),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 10,
                color: active ? AppColors.secondary : AppColors.textHint,
                fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
          ]),
        ),
      ),
    );
  }

  Widget _navBadge(int idx, IconData on, IconData off, String label, int count) {
    final active = _idx == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _idx = idx),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppColors.secondary.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(clipBehavior: Clip.none, children: [
              Icon(active ? on : off,
                  color: active ? AppColors.secondary : AppColors.textHint, size: 24),
              if (count > 0) Positioned(top: -4, right: -6,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                      color: AppColors.error, shape: BoxShape.circle),
                  child: Text('$count', style: const TextStyle(
                      color: Colors.white, fontSize: 9,
                      fontWeight: FontWeight.w700)),
                ),
              ),
            ]),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 10,
                color: active ? AppColors.secondary : AppColors.textHint,
                fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
          ]),
        ),
      ),
    );
  }
}
