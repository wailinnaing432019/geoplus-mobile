import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../engagement/domain/entities/engagement_entities.dart';
import '../../../engagement/presentation/providers/engagement_provider.dart';
import '../../../engagement/presentation/screens/announcements_screen.dart';
import '../../../engagement/presentation/screens/company_rules_screen.dart';
import '../../../engagement/presentation/screens/directory_screen.dart';
import '../../../engagement/presentation/screens/holidays_screen.dart';
import '../../../requests/presentation/screens/adjustment_screen.dart';
import '../../../requests/presentation/screens/overtime_screen.dart';
import '../providers/attendance_provider.dart';
import '../widgets/fake_gps_banner.dart';
import '../widgets/geofence_status_card.dart';
import '../widgets/live_clock_card.dart';

class AttendanceHomeScreen extends ConsumerWidget {
  const AttendanceHomeScreen({super.key});

  Future<void> _handleCheckIn(
    BuildContext context,
    WidgetRef ref,
    AppStrings s,
  ) async {
    final picker = ImagePicker();
    XFile? selfie;

    try {
      selfie = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 75,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.cameraUnavailableMsg)),
        );
      }
    }

    if (selfie == null && context.mounted) {
      final proceedWithoutPhoto = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(s.noSelfieTitle),
          content: Text(s.noSelfieBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(s.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(s.checkInBtn),
            ),
          ],
        ),
      );
      if (proceedWithoutPhoto != true) return;
    }

    await ref
        .read(attendanceDashboardProvider.notifier)
        .checkIn(photoPath: selfie?.path);
  }

  HolidayEntity? _findNextHoliday(List<HolidayEntity> holidays) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    for (final h in holidays) {
      final parsed = DateTime.tryParse(h.date);
      if (parsed != null && !parsed.isBefore(today)) {
        return h;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).asData?.value.user;
    final dashboardAsync = ref.watch(attendanceDashboardProvider);
    final announcementsAsync = ref.watch(announcementsProvider);
    final holidaysAsync = ref.watch(holidaysProvider);
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);

    final pinnedAnnouncement = announcementsAsync.asData?.value
            .where((a) => a.isPinned)
            .firstOrNull ??
        announcementsAsync.asData?.value.firstOrNull;
    final nextHoliday =
        _findNextHoliday(holidaysAsync.asData?.value ?? const []);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(s.attendanceTitle),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_rounded),
            onPressed: () {
              ref.read(attendanceDashboardProvider.notifier).refreshAll();
              ref.invalidate(announcementsProvider);
              ref.invalidate(holidaysProvider);
            },
          ),
        ],
      ),
      body: dashboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (state) {
          final today = state.todayAttendance;
          final canCheckIn =
              today == null && !state.isFakeGpsDetected && !state.isSubmitting;
          final canCheckOut = today != null &&
              !today.hasCheckedOut &&
              !state.isFakeGpsDetected &&
              !state.isSubmitting;

          return RefreshIndicator(
            onRefresh: () async {
              await ref
                  .read(attendanceDashboardProvider.notifier)
                  .refreshAll();
              ref.invalidate(announcementsProvider);
              ref.invalidate(holidaysProvider);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                LiveClockCard(
                  employeeName: user?.name ?? 'Employee',
                  shift: user?.shift,
                ),
                const SizedBox(height: 14),
                if (pinnedAnnouncement != null) ...[
                  _PinnedAnnouncementBanner(
                    announcement: pinnedAnnouncement,
                    label: s.pinnedAnnouncement,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AnnouncementsScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (nextHoliday != null) ...[
                  _UpcomingHolidayCard(
                    holiday: nextHoliday,
                    s: s,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const HolidaysScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (state.isFakeGpsDetected) ...[
                  const FakeGpsBanner(),
                  const SizedBox(height: 12),
                ],
                if (state.hasPendingOfflineCheckIn) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.cloud_upload_outlined,
                          color: Color(0xFF059669),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Offline check-in queued. Tap Sync when connected.',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF065F46),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: state.isSubmitting
                              ? null
                              : () => ref
                                  .read(attendanceDashboardProvider.notifier)
                                  .syncPendingCheckIn(),
                          child: const Text('Sync Now'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (state.actionError != null) ...[
                  _StatusBanner(
                    message: state.actionError!,
                    isError: true,
                  ),
                  const SizedBox(height: 12),
                ],
                if (state.actionSuccess != null) ...[
                  _StatusBanner(
                    message: state.actionSuccess!,
                    isError: false,
                  ),
                  const SizedBox(height: 12),
                ],
                GeofenceStatusCard(
                  dashboardState: state,
                  branch: user?.branch,
                  onRefreshLocation: () => ref
                      .read(attendanceDashboardProvider.notifier)
                      .refreshLocation(),
                  onToggleFieldWork: (val) => ref
                      .read(attendanceDashboardProvider.notifier)
                      .toggleFieldWork(val),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: canCheckIn
                            ? () => _handleCheckIn(context, ref, s)
                            : null,
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: Text(
                          state.isSubmitting && today == null
                              ? s.checkingIn
                              : s.checkInBtn,
                          textAlign: TextAlign.center,
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF059669),
                          padding: const EdgeInsets.symmetric(
                            vertical: 15,
                            horizontal: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: canCheckOut
                            ? () => ref
                                .read(attendanceDashboardProvider.notifier)
                                .checkOut()
                            : null,
                        icon: const Icon(Icons.logout_rounded),
                        label: Text(
                          state.isSubmitting && today != null
                              ? s.checkingOut
                              : s.checkOutBtn,
                          textAlign: TextAlign.center,
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF0F766E),
                          padding: const EdgeInsets.symmetric(
                            vertical: 15,
                            horizontal: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (today != null) ...[
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                s.todayAttendance,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              Chip(
                                label: Text(
                                  s.statusLabel(today.status),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                backgroundColor: today.status == 'late'
                                    ? const Color(0xFFFEF3C7)
                                    : const Color(0xFFECFDF5),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${s.checkInTimeLabel}: ${DateFormat('HH:mm:ss').format(today.checkInTime.toLocal())}'
                            '${today.lateMinutes > 0 ? ' ${s.lateMinutesText(today.lateMinutes)}' : ''}',
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            today.checkOutTime != null
                                ? '${s.checkOutTimeLabel}: ${DateFormat('HH:mm:ss').format(today.checkOutTime!.toLocal())} • ${s.workedMinutesText(today.workMinutes)}'
                                : '${s.checkOutTimeLabel}: ${s.checkOutPending}',
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text(
                  s.quickActions,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.05,
                  children: [
                    _QuickActionTile(
                      icon: Icons.more_time_rounded,
                      label: s.actionOvertime,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const OvertimeScreen()),
                      ),
                    ),
                    _QuickActionTile(
                      icon: Icons.edit_calendar_rounded,
                      label: s.actionMissedPunch,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdjustmentScreen(),
                        ),
                      ),
                    ),
                    _QuickActionTile(
                      icon: Icons.campaign_outlined,
                      label: s.actionAnnouncements,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AnnouncementsScreen(),
                        ),
                      ),
                    ),
                    _QuickActionTile(
                      icon: Icons.gavel_rounded,
                      label: s.actionRules,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CompanyRulesScreen(),
                        ),
                      ),
                    ),
                    _QuickActionTile(
                      icon: Icons.celebration_outlined,
                      label: s.actionHolidays,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const HolidaysScreen(),
                        ),
                      ),
                    ),
                    _QuickActionTile(
                      icon: Icons.groups_outlined,
                      label: s.actionDirectory,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const DirectoryScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PinnedAnnouncementBanner extends StatelessWidget {
  const _PinnedAnnouncementBanner({
    required this.announcement,
    required this.label,
    required this.onTap,
  });

  final AnnouncementEntity announcement;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFA7F3D0)),
        ),
        child: Row(
          children: [
            const Icon(Icons.campaign_rounded, color: Color(0xFF059669)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF059669),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    announcement.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF065F46),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF059669)),
          ],
        ),
      ),
    );
  }
}

class _UpcomingHolidayCard extends StatelessWidget {
  const _UpcomingHolidayCard({
    required this.holiday,
    required this.s,
    required this.onTap,
  });

  final HolidayEntity holiday;
  final AppStrings s;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final parsed = DateTime.tryParse(holiday.date);
    final days = parsed != null ? parsed.difference(today).inDays : 0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: const Border.fromBorderSide(
            BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_month_rounded, color: Color(0xFF059669)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.upcomingHoliday,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  Text(
                    '${holiday.title} (${holiday.date})',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: Text(
                s.daysLeft(days < 0 ? 0 : days),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF065F46),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFECFDF5),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFF059669), size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isError ? const Color(0xFFFFF1F2) : const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isError ? const Color(0xFFFDA4AF) : const Color(0xFF6EE7B7),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: isError ? const Color(0xFFE11D48) : const Color(0xFF059669),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color:
                    isError ? const Color(0xFF9F1239) : const Color(0xFF065F46),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
