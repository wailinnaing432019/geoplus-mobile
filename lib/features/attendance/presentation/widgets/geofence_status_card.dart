import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/branch_entity.dart';
import '../providers/attendance_provider.dart';

class GeofenceStatusCard extends ConsumerWidget {
  const GeofenceStatusCard({
    super.key,
    required this.dashboardState,
    required this.branch,
    required this.onRefreshLocation,
    required this.onToggleFieldWork,
    this.onFieldWorkRemarkChanged,
    this.branchOverridden = false,
  });

  final AttendanceDashboardState dashboardState;
  final BranchEntity? branch;
  final VoidCallback onRefreshLocation;
  final ValueChanged<bool> onToggleFieldWork;
  final ValueChanged<String>? onFieldWorkRemarkChanged;
  final bool branchOverridden;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);
    final distance = dashboardState.distanceMeters;
    final radius = branch?.radiusMeters ?? 100;
    final withinRange = distance != null && distance <= radius;

    return Card(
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
              children: [
                Icon(
                  Icons.my_location_rounded,
                  color: withinRange
                      ? const Color(0xFF059669)
                      : const Color(0xFFD97706),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          branch?.name ?? s.noBranchAssigned,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      if (branchOverridden) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFFDE68A),
                            ),
                          ),
                          child: Text(
                            s.temporaryBranchBadge,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFB45309),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: dashboardState.isLoadingLocation
                      ? null
                      : onRefreshLocation,
                  icon: dashboardState.isLoadingLocation
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF059669),
                          ),
                        )
                      : const Icon(Icons.refresh_rounded, size: 20),
                  tooltip: s.refresh,
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (dashboardState.locationError != null)
              Text(
                dashboardState.locationError!,
                style: const TextStyle(color: AppColors.danger, fontSize: 12.5),
              )
            else if (distance != null) ...[
              Text(
                s.distanceToOffice(distance.toStringAsFixed(0), radius),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: withinRange || dashboardState.isFieldWork
                      ? AppColors.emeraldDark
                      : AppColors.amber,
                ),
              ),
              const SizedBox(height: 4),
              if (!dashboardState.isFieldWork)
                Text(
                  withinRange ? s.insideGeofence : s.outsideGeofence,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
            ] else
              Text(
                s.acquiringGps,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textMuted,
                ),
              ),
            if (branch?.requireWifiBssid == true) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.wifi_lock_rounded,
                    size: 14,
                    color: AppColors.emerald,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      s.wifiGuardBadge,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.emeraldDark,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const Divider(height: 20),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              activeTrackColor: const Color(0xFF059669),
              title: Text(
                s.fieldWorkTitle,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1E293B),
                ),
              ),
              subtitle: Text(
                s.fieldWorkSubtitle,
                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              value: dashboardState.isFieldWork,
              onChanged: onToggleFieldWork,
            ),
            if (dashboardState.isFieldWork &&
                dashboardState.todayAttendance == null) ...[
              const SizedBox(height: 8),
              TextFormField(
                initialValue: dashboardState.fieldWorkRemark,
                onChanged: onFieldWorkRemarkChanged,
                decoration: InputDecoration(
                  labelText: s.fieldWorkRemarkLabel,
                  hintText: s.fieldWorkRemarkHint,
                  isDense: true,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
