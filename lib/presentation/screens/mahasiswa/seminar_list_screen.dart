import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/seminar_provider.dart';
import '../../widgets/seminar/seminar_card.dart';
import 'seminar_detail_screen.dart';

class SeminarListScreen extends StatefulWidget {
  const SeminarListScreen({super.key});
  @override
  State<SeminarListScreen> createState() => _SeminarListScreenState();
}

class _SeminarListScreenState extends State<SeminarListScreen> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  final List<String> _categories = [
    '',
    'teknologi',
    'bisnis',
    'kesehatan',
    'pendidikan',
    'seni',
    'hukum',
    'lingkungan',
    'lainnya'
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SeminarProvider>().fetchSeminars(refresh: true);
    });
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      context.read<SeminarProvider>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().user;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        controller: _scrollCtrl,
        slivers: [
          // ── App Bar ───────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration:
                    const BoxDecoration(gradient: AppColors.primaryGradient),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 80),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      'Halo, ${user?.name.split(' ').first ?? ''}! 👋',
                                      style: GoogleFonts.poppins(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white)),
                                  Text('Temukan seminar menarik untukmu',
                                      style: GoogleFonts.poppins(
                                          fontSize: 13, color: Colors.white70)),
                                ],
                              ),
                            ),
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.white.withValues(alpha: 0.2),
                              child: Text(
                                (user?.name.isNotEmpty == true)
                                    ? user!.name[0].toUpperCase()
                                    : 'U',
                                style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 20),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              collapseMode: CollapseMode.parallax,
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1), blurRadius: 8)
                    ],
                  ),
                  child: TextField(
                    controller: _searchCtrl,
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Cari seminar, pemateri...',
                      hintStyle: GoogleFonts.poppins(
                          fontSize: 13, color: AppColors.textHint),
                      prefixIcon: const Icon(Icons.search_rounded,
                          size: 20, color: AppColors.textHint),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                context.read<SeminarProvider>().setSearch('');
                              })
                          : null,
                    ),
                    onChanged: (v) {
                      setState(() {});
                      if (v.length >= 3 || v.isEmpty) {
                        context.read<SeminarProvider>().setSearch(v);
                      }
                    },
                  ),
                ),
              ),
            ),
          ),

          // ── Category chips ────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Consumer<SeminarProvider>(
              builder: (_, prov, __) => SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: _categories.length,
                  itemBuilder: (_, i) {
                    final cat = _categories[i];
                    final label = cat.isEmpty ? 'Semua' : cat;
                    final selected = prov.selectedCategory == cat;
                    return GestureDetector(
                      onTap: () => prov.setCategory(cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.divider),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.3),
                                      blurRadius: 6)
                                ]
                              : [],
                        ),
                        child: Row(children: [
                          if (cat.isNotEmpty) ...[
                            Icon(AppUtils.categoryIcon(cat),
                                size: 13,
                                color: selected
                                    ? Colors.white
                                    : AppColors.textSecondary),
                            const SizedBox(width: 4),
                          ],
                          Text(
                              label.isEmpty
                                  ? 'Semua'
                                  : label[0].toUpperCase() + label.substring(1),
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: selected
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400)),
                        ]),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // ── Seminar list ──────────────────────────────────────────────
          Consumer<SeminarProvider>(
            builder: (_, prov, __) {
              if (prov.isLoading && prov.seminars.isEmpty) {
                return SliverList(
                    delegate: SliverChildBuilderDelegate(
                        (_, __) => _ShimmerCard(),
                        childCount: 4));
              }
              if (prov.seminars.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_busy_rounded,
                            size: 64, color: AppColors.textHint),
                        const SizedBox(height: 16),
                        Text('Belum ada seminar tersedia',
                            style: GoogleFonts.poppins(
                                color: AppColors.textSecondary, fontSize: 14)),
                      ],
                    ),
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      if (i == prov.seminars.length) {
                        return prov.isLoadingMore
                            ? const Center(
                                child: Padding(
                                    padding: EdgeInsets.all(16),
                                    child: CircularProgressIndicator()))
                            : const SizedBox.shrink();
                      }
                      final s = prov.seminars[i];
                      return SeminarCard(
                        seminar: s,
                        onTap: () => Navigator.push(
                            ctx,
                            MaterialPageRoute(
                                builder: (_) =>
                                    SeminarDetailScreen(seminarId: s.id))),
                      );
                    },
                    childCount: prov.seminars.length + 1,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }
}

// ── Shimmer placeholder ──────────────────────────────────────────────────────
class _ShimmerCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      height: 280,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
