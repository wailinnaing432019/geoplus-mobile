import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../engagement/domain/entities/engagement_entities.dart';
import '../../../engagement/presentation/providers/engagement_provider.dart';
import '../../../engagement/presentation/screens/announcements_screen.dart';
import '../../../engagement/presentation/screens/company_rules_screen.dart';
import '../../../engagement/presentation/screens/directory_screen.dart';
import '../../../engagement/presentation/screens/holidays_screen.dart';
import '../../../manager/manager_screen.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';
import '../../../notifications/presentation/screens/notifications_sheet.dart';
import '../../../onboarding/presentation/screens/onboarding_screen.dart';
import '../../../payroll/presentation/screens/my_payslips_screen.dart';
import '../../../requests/presentation/screens/adjustment_screen.dart';
import '../../../requests/presentation/screens/overtime_screen.dart';
import '../providers/attendance_provider.dart';
import '../widgets/fake_gps_banner.dart';
import '../widgets/geofence_status_card.dart';
import '../widgets/live_clock_card.dart';
import 'qr_scanner_screen.dart';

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

  Future<void> _handleQrCheckIn(
    BuildContext context,
    WidgetRef ref,
    AppStrings s,
  ) async {
    final scanned = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => QrScannerScreen(
          title: s.scanQrTitle,
          hint: s.scanQrHint,
        ),
      ),
    );
    if (scanned == null || scanned.trim().isEmpty || !context.mounted) return;

    XFile? selfie;
    final takeSelfie = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.qrSelfieTitle),
        content: Text(s.qrSelfieBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.skipAndCheckInBtn),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.emerald),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.takeSelfieBtn),
          ),
        ],
      ),
    );

    if (!context.mounted) return;
    if (takeSelfie == true) {
      try {
        selfie = await ImagePicker().pickImage(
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
    }

    if (!context.mounted) return;
    await ref
        .read(attendanceDashboardProvider.notifier)
        .qrCheckIn(qrToken: scanned.trim(), photoPath: selfie?.path);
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
    final notifState =
        ref.watch(notificationsProvider).asData?.value ?? const NotificationsState();
    final unreadNotifs = notifState.unreadCount;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(s.attendanceTitle),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: s.notificationsTitle,
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  builder: (_) => const NotificationsSheet(),
                ),
              ),
              if (unreadNotifs > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.danger,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        unreadNotifs > 9 ? '9+' : '$unreadNotifs',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.sync_rounded),
            onPressed: () {
              ref.read(attendanceDashboardProvider.notifier).refreshAll();
              ref.invalidate(announcementsProvider);
              ref.invalidate(holidaysProvider);
              ref.read(notificationsProvider.notifier).refresh();
            },
          ),
        ],
      ),
      body: dashboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s.unexpectedErrorMsg,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                  ),
                  onPressed: () => ref.invalidate(attendanceDashboardProvider),
                  child: Text(s.retryBtn),
                ),
              ],
            ),
          ),
        ),
        data: (state) {
          final today = state.todayAttendance;
          final isNotEmployed =
              user?.todaySchedule?.status == 'not_employed';
          final isAccountInactive = user != null && !user.isActive;
          final branch = user?.activeBranch;
          final withinGeofence = branch == null ||
              (state.distanceMeters != null &&
                  state.distanceMeters! <= branch.radiusMeters);
          final isBlockedByGeofence =
              !state.isFieldWork && branch != null && !withinGeofence;
          final companySubExpired = state.isSubscriptionExpired ||
              user?.company?.status == 'expired' ||
              user?.company?.status == 'suspended';
          final needsOnboarding = user?.needsOnboarding ?? false;
          final onboardingMandatory = needsOnboarding &&
              (user?.company?.onboardingMandatoryBeforeCheckin ?? false);

          final canBaseAction = !isNotEmployed &&
              !isAccountInactive &&
              !state.isFakeGpsDetected &&
              !state.isSubmitting &&
              !companySubExpired;

          final canCheckIn =
              today == null && canBaseAction && !isBlockedByGeofence && !onboardingMandatory;
          final canQrCheckIn = today == null &&
              canBaseAction &&
              !onboardingMandatory &&
              (branch?.kioskQrEnabled ?? true) &&
              (user?.company?.hasFeature('kiosk_qr_enabled', fallback: true) ??
                  true);
          final canCheckOut =
              today != null && !today.hasCheckedOut && canBaseAction;

          return RefreshIndicator(
            onRefresh: () async {
              await ref
                  .read(attendanceDashboardProvider.notifier)
                  .refreshAll();
              ref.invalidate(announcementsProvider);
              ref.invalidate(holidaysProvider);
              await ref.read(notificationsProvider.notifier).refresh();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                LiveClockCard(
                  employeeName: user?.name ?? 'Employee',
                  shift: user?.shift,
                  todaySchedule: user?.todaySchedule,
                ),
                if (needsOnboarding) ...[
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                      );
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: onboardingMandatory
                            ? const Color(0xFFFFFBEB)
                            : const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: onboardingMandatory
                              ? const Color(0xFFFDE68A)
                              : const Color(0xFFA7F3D0),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.badge_outlined,
                            color: onboardingMandatory
                                ? const Color(0xFFD97706)
                                : AppColors.emerald,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  onboardingMandatory
                                      ? 'Complete Your Profile (Required)'
                                      : 'Complete Your Profile',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textHeading,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                const Text(
                                  'Tap to fill in your Myanmar NRC & personal details.',
                                  style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                ],
                if (companySubExpired) ...[
                  const SizedBox(height: 12),
                  _StatusBanner(
                    message: s.subscriptionExpiredBanner,
                    isError: true,
                  ),
                ],
                if (isAccountInactive) ...[
                  const SizedBox(height: 12),
                  _StatusBanner(
                    message: s.inactiveAccountTitle,
                    isError: true,
                  ),
                ],
                if (isNotEmployed) ...[
                  const SizedBox(height: 12),
                  _StatusBanner(
                    message:
                        '${s.notEmployedTitle}: ${user?.todaySchedule?.label ?? ''}',
                    isError: true,
                  ),
                ],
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
                          color: AppColors.emerald,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.offlineQueuedBanner,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.emeraldDeep,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: state.isSubmitting
                              ? null
                              : () => ref
                                  .read(attendanceDashboardProvider.notifier)
                                  .syncPendingCheckIn(),
                          child: Text(s.syncNowBtn),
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
                  branch: user?.activeBranch,
                  branchOverridden:
                      user?.todaySchedule?.branchOverridden ?? false,
                  onRefreshLocation: () => ref
                      .read(attendanceDashboardProvider.notifier)
                      .refreshLocation(),
                  onToggleFieldWork: (val) => ref
                      .read(attendanceDashboardProvider.notifier)
                      .toggleFieldWork(val),
                  onFieldWorkRemarkChanged: (val) => ref
                      .read(attendanceDashboardProvider.notifier)
                      .setFieldWorkRemark(val),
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
                          backgroundColor: AppColors.emeraldDark,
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
                if (today == null &&
                    isBlockedByGeofence &&
                    canBaseAction &&
                    !state.isLoadingLocation) ...[
                  const SizedBox(height: 8),
                  Text(
                    s.outsideRangeBlockedHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.amberDark,
                    ),
                  ),
                ],
                if (canQrCheckIn) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => _handleQrCheckIn(context, ref, s),
                    icon: const Icon(
                      Icons.qr_code_scanner_rounded,
                      color: AppColors.emerald,
                    ),
                    label: Text(
                      s.scanQrCheckInBtn,
                      style: const TextStyle(
                        color: AppColors.emeraldDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      side: const BorderSide(color: AppColors.emeraldBorder),
                      backgroundColor: AppColors.emeraldLight,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                if (today != null) ...[
                  if (today.selfieStatus == 'flagged') ...[
                    _StatusBanner(
                      message: today.auditNote != null &&
                              today.auditNote!.isNotEmpty
                          ? '${s.selfieFlaggedTitle}: ${today.auditNote}'
                          : s.selfieFlaggedTitle,
                      isError: true,
                    ),
                    const SizedBox(height: 12),
                  ],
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
                              Expanded(
                                child: Text(
                                  s.todayAttendance,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                    color: AppColors.textHeading,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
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
                if (user?.isManager ?? false) ...[
                  Card(
                    elevation: 0,
                    color: const Color(0xFFECFDF5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Color(0xFFA7F3D0)),
                    ),
                    child: ListTile(
                      leading: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFF059669),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.fact_check_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        s.managerApprovalsTitle,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF065F46),
                        ),
                      ),
                      subtitle: Text(
                        s.managerApprovalsSubtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF047857),
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFF059669),
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ManagerInboxScreen(),
                        ),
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
                  childAspectRatio: 0.90,
                  children: [
                    _QuickActionTile(
                      icon: Icons.payments_outlined,
                      label: s.myPayslipsTitle,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MyPayslipsScreen(),
                        ),
                      ),
                    ),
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
        color: isError ? AppColors.dangerLight : AppColors.emeraldLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isError ? AppColors.dangerBorder : AppColors.emeraldBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check_circle_outline,
            color: isError ? AppColors.danger : AppColors.emerald,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: isError ? AppColors.dangerDark : AppColors.emeraldDeep,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
