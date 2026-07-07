import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/seminar_model.dart';
import '../common/status_badge.dart';

class SeminarCard extends StatelessWidget {
  final SeminarModel seminar;
  final VoidCallback onTap;
  final bool showActions;

  const SeminarCard({
    super.key,
    required this.seminar,
    required this.onTap,
    this.showActions = false,
  });

  @override
  Widget build(BuildContext context) {
    final catColor = AppUtils.categoryColor(seminar.category);
    final fillPercent = seminar.quota > 0
        ? (seminar.registeredCount / seminar.quota).clamp(0.0, 1.0)
        : 0.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header (poster atau gradient) ─────────────────────────────
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [catColor, catColor.withValues(alpha: 0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: seminar.posterUrl != null
                    ? CachedNetworkImage(
                        imageUrl: seminar.posterUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: Colors.white)),
                        errorWidget: (context, url, error) => _buildPosterPlaceholder(catColor),
                      )
                    : _buildPosterPlaceholder(catColor),
              ),
            ),

            // ── Body ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category chip + Status
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: catColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(children: [
                          Icon(AppUtils.categoryIcon(seminar.category),
                              size: 12, color: catColor),
                          const SizedBox(width: 4),
                          Text(seminar.category,
                              style: GoogleFonts.poppins(
                                  fontSize: 11, color: catColor,
                                  fontWeight: FontWeight.w600)),
                        ]),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(status: seminar.status, small: true),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Title
                  Text(seminar.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                          fontSize: 15, fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 8),

                  // Speaker
                  _infoRow(Icons.person_outline_rounded, seminar.speaker),
                  const SizedBox(height: 4),

                  // Location
                  _infoRow(Icons.location_on_outlined, seminar.location),
                  const SizedBox(height: 4),

                  // Date & Time
                  _infoRow(Icons.calendar_today_outlined,
                      '${AppUtils.formatDate(seminar.date)}  •  ${AppUtils.formatTimeRange(seminar.startTime, seminar.endTime)}'),
                  const SizedBox(height: 14),

                  // Quota progress
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Peserta',
                                    style: GoogleFonts.poppins(
                                        fontSize: 11, color: AppColors.textSecondary)),
                                Text(
                                    '${seminar.registeredCount}/${seminar.quota}',
                                    style: GoogleFonts.poppins(
                                        fontSize: 11, fontWeight: FontWeight.w600,
                                        color: seminar.isFull
                                            ? AppColors.error
                                            : AppColors.textPrimary)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: fillPercent,
                                minHeight: 5,
                                backgroundColor: AppColors.divider,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  fillPercent >= 0.9 ? AppColors.error
                                      : fillPercent >= 0.7 ? AppColors.warning
                                      : AppColors.success,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (seminar.isFull) ...[
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.errorLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('Penuh',
                              style: GoogleFonts.poppins(
                                  fontSize: 11, color: AppColors.error,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                  fontSize: 12, color: AppColors.textSecondary)),
        ),
      ],
    );
  }

  Widget _buildPosterPlaceholder(Color color) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(AppUtils.categoryIcon(seminar.category),
              size: 40, color: Colors.white.withValues(alpha: 0.8)),
          const SizedBox(height: 4),
          Text('SEMINAR',
              style: GoogleFonts.poppins(
                  fontSize: 11, color: Colors.white.withValues(alpha: 0.7),
                  fontWeight: FontWeight.w700, letterSpacing: 2)),
        ],
      ),
    );
  }
}
