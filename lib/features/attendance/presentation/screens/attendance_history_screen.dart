import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/attendance_entity.dart';
import '../providers/attendance_provider.dart';

class AttendanceHistoryScreen extends ConsumerStatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  ConsumerState<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState
    extends ConsumerState<AttendanceHistoryScreen> {
  bool _calendarMode = true;
  String? _selectedDate;

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(attendanceHistoryProvider);
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(s.attendanceHistoryTitle),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: historyAsync.when(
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
                  onPressed: () => ref.invalidate(attendanceHistoryProvider),
                  child: Text(s.retryBtn),
                ),
              ],
            ),
          ),
        ),
        data: (state) {
          final monthLabel = DateFormat(
            'MMMM yyyy',
          ).format(DateTime(state.year, state.month, 1));
          final startDay =
              ref.watch(authProvider).asData?.value.user?.company?.payrollCycleStartDay ?? 1;
          final isCutoffCycle = startDay > 1;

          final days = state.calendarDays;
          final selectedDay = days.isEmpty
              ? null
              : days.cast<AttendanceCalendarDayEntity?>().firstWhere(
                  (d) => d?.date == _selectedDate,
                  orElse: () => days.cast<AttendanceCalendarDayEntity?>().firstWhere(
                    (d) => d?.date == state.today,
                    orElse: () => days.first,
                  ),
                );
          final selectedRecord = selectedDay == null
              ? null
              : state.records.cast<AttendanceEntity?>().firstWhere(
                  (r) => r?.date == selectedDay.date,
                  orElse: () => null,
                );

          return Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {
                            setState(() => _selectedDate = null);
                            ref
                                .read(attendanceHistoryProvider.notifier)
                                .changeMonth(-1);
                          },
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                isCutoffCycle ? '$monthLabel Cycle' : monthLabel,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textHeading,
                                ),
                              ),
                              if (state.periodLabel.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isCutoffCycle
                                        ? const Color(0xFFECFDF5)
                                        : const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: isCutoffCycle
                                          ? const Color(0xFFA7F3D0)
                                          : const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.date_range_rounded,
                                        size: 12,
                                        color: isCutoffCycle
                                            ? const Color(0xFF047857)
                                            : AppColors.textMuted,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          isCutoffCycle
                                              ? '${state.periodLabel} (Cutoff $startDay)'
                                              : state.periodLabel,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: isCutoffCycle
                                                ? const Color(0xFF047857)
                                                : AppColors.textMuted,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() => _selectedDate = null);
                            ref
                                .read(attendanceHistoryProvider.notifier)
                                .changeMonth(1);
                          },
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _SummaryChip(
                          label: s.presentCountLabel,
                          value: '${state.presentCount}',
                          color: const Color(0xFF059669),
                          bgColor: const Color(0xFFECFDF5),
                        ),
                        const SizedBox(width: 6),
                        _SummaryChip(
                          label: s.lateCountLabel,
                          value: '${state.lateCount}',
                          color: const Color(0xFFD97706),
                          bgColor: const Color(0xFFFFFBEB),
                        ),
                        const SizedBox(width: 6),
                        _SummaryChip(
                          label: s.absentCountLabel,
                          value: '${state.absentCount}',
                          color: const Color(0xFFDC2626),
                          bgColor: const Color(0xFFFEF2F2),
                        ),
                        const SizedBox(width: 6),
                        _SummaryChip(
                          label: s.hoursCountLabel,
                          value: state.summaryTotalHours > 0
                              ? '${state.summaryTotalHours.toStringAsFixed(1)}h'
                              : '${(state.totalWorkMinutes / 60).toStringAsFixed(1)}h',
                          color: const Color(0xFF0F766E),
                          bgColor: const Color(0xFFF0FDFA),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          _ViewTabButton(
                            icon: Icons.calendar_month_rounded,
                            label: s.calendarViewLabel,
                            active: _calendarMode,
                            onTap: () => setState(() => _calendarMode = true),
                          ),
                          _ViewTabButton(
                            icon: Icons.format_list_bulleted_rounded,
                            label: s.listViewLabel,
                            active: !_calendarMode,
                            onTap: () => setState(() => _calendarMode = false),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: state.errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state.errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.dangerDark,
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.emerald,
                                ),
                                onPressed: () => ref
                                    .read(attendanceHistoryProvider.notifier)
                                    .refresh(),
                                child: Text(s.retryBtn),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _calendarMode
                    ? _buildCalendarBody(state, days, selectedDay, selectedRecord, s, isCutoffCycle)
                    : _buildListBody(state, s),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCalendarBody(
    AttendanceHistoryState state,
    List<AttendanceCalendarDayEntity> days,
    AttendanceCalendarDayEntity? selectedDay,
    AttendanceEntity? selectedRecord,
    AppStrings s,
    bool isCutoffCycle,
  ) {
    if (days.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => ref.read(attendanceHistoryProvider.notifier).refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 80),
            Center(
              child: Text(
                s.noHistoryLogs,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      );
    }

    final firstDate = DateTime.tryParse(days.first.date);
    final leadingBlanks = firstDate != null ? (firstDate.weekday - 1) : 0;
    final weekdays = s.shortWeekdayHeaders;

    return RefreshIndicator(
      onRefresh: () => ref.read(attendanceHistoryProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                Row(
                  children: weekdays
                      .map(
                        (w) => Expanded(
                          child: Center(
                            child: Text(
                              w,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: leadingBlanks + days.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (_, idx) {
                    if (idx < leadingBlanks) {
                      return const SizedBox.shrink();
                    }
                    final day = days[idx - leadingBlanks];
                    final isSelected = selectedDay?.date == day.date;
                    final isToday = day.date == state.today;
                    final style = _dayVisual(day);
                    final parsedDate = DateTime.tryParse(day.date);
                    final dayNum = parsedDate?.day ??
                        (day.date.length >= 10
                            ? int.tryParse(day.date.substring(8, 10)) ?? 0
                            : 0);
                    final showMonthTag = isCutoffCycle &&
                        parsedDate != null &&
                        (idx == leadingBlanks || dayNum == 1);
                    final dayLabel = showMonthTag
                        ? DateFormat('MMM d').format(parsedDate)
                        : '$dayNum';

                    return GestureDetector(
                      onTap: () => setState(() => _selectedDate = day.date),
                      child: Container(
                        decoration: BoxDecoration(
                          color: style.bgColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF0F172A)
                                : isToday
                                    ? const Color(0xFF059669)
                                    : style.borderColor,
                            width: isSelected || isToday ? 1.6 : 1,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                dayLabel,
                                style: TextStyle(
                                  fontSize: showMonthTag ? 9.5 : 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: style.textColor,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            if (style.shortLabel.isNotEmpty)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (style.dotColor != null) ...[
                                    Container(
                                      width: 5,
                                      height: 5,
                                      decoration: BoxDecoration(
                                        color: style.dotColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                  ],
                                  Text(
                                    style.shortLabel,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                      color: style.textColor,
                                    ),
                                  ),
                                ],
                              )
                            else
                              const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    _LegendItem(color: AppColors.emerald, label: s.legendPresent),
                    _LegendItem(color: AppColors.amber, label: s.legendLate),
                    _LegendItem(color: AppColors.amberDark, label: s.legendHalfDay),
                    _LegendItem(color: AppColors.danger, label: s.legendAbsent),
                    _LegendItem(color: AppColors.purple, label: s.legendLeave),
                    _LegendItem(color: AppColors.info, label: s.legendHoliday),
                    _LegendItem(color: AppColors.textSubtle, label: s.legendOff),
                  ],
                ),
              ],
            ),
          ),
          if (selectedDay != null) ...[
            const SizedBox(height: 14),
            _DayDetailCard(
              day: selectedDay,
              matchingRecord: selectedRecord,
              s: s,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildListBody(AttendanceHistoryState state, AppStrings s) {
    if (state.records.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => ref.read(attendanceHistoryProvider.notifier).refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 80),
            Center(
              child: Text(
                s.noHistoryLogs,
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(attendanceHistoryProvider.notifier).refresh(),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: state.records.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, idx) {
          final item = state.records[idx];
          final isLate = item.status == 'late';
          final isHalf = item.status == 'half_day';

          final badgeColor = isLate
              ? const Color(0xFFFEF3C7)
              : isHalf
                  ? const Color(0xFFE2E8F0)
                  : const Color(0xFFD1FAE5);
          final badgeTextColor = isLate
              ? const Color(0xFFB45309)
              : isHalf
                  ? const Color(0xFF334155)
                  : const Color(0xFF065F46);

          return Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              title: Row(
                children: [
                  Text(
                    item.date,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  if (item.selfieStatus == 'flagged') ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.dangerLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        s.flaggedBadge,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.dangerDark,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${s.checkInTimeLabel}: ${DateFormat('HH:mm').format(item.checkInTime.toLocal())}'
                  '  •  ${s.checkOutTimeLabel}: ${item.checkOutTime != null ? DateFormat('HH:mm').format(item.checkOutTime!.toLocal()) : '—'}'
                  '  •  ${s.formatWorkDuration(item.workMinutes)}',
                  style: const TextStyle(fontSize: 12.5),
                ),
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  s.statusLabel(item.status),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: badgeTextColor,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DayVisualStyle {
  const _DayVisualStyle({
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
    required this.shortLabel,
    this.dotColor,
  });

  final Color bgColor;
  final Color borderColor;
  final Color textColor;
  final String shortLabel;
  final Color? dotColor;
}

_DayVisualStyle _dayVisual(AttendanceCalendarDayEntity day) {
  if (day.rawStatus == 'half_day') {
    return const _DayVisualStyle(
      bgColor: Color(0xFFFFFBEB),
      borderColor: Color(0xFFFDE68A),
      textColor: Color(0xFF92400E),
      shortLabel: 'H½',
      dotColor: Color(0xFFD97706),
    );
  }

  switch (day.status) {
    case 'present':
      return const _DayVisualStyle(
        bgColor: Color(0xFFECFDF5),
        borderColor: Color(0xFFA7F3D0),
        textColor: Color(0xFF065F46),
        shortLabel: 'P',
        dotColor: Color(0xFF059669),
      );
    case 'late':
      return const _DayVisualStyle(
        bgColor: Color(0xFFFFFBEB),
        borderColor: Color(0xFFFDE68A),
        textColor: Color(0xFF92400E),
        shortLabel: 'L',
        dotColor: Color(0xFFD97706),
      );
    case 'absent':
      return const _DayVisualStyle(
        bgColor: Color(0xFFFEF2F2),
        borderColor: Color(0xFFFECACA),
        textColor: Color(0xFF991B1B),
        shortLabel: 'A',
        dotColor: Color(0xFFDC2626),
      );
    case 'leave':
      return const _DayVisualStyle(
        bgColor: Color(0xFFFAF5FF),
        borderColor: Color(0xFFE9D5FF),
        textColor: Color(0xFF6B21A8),
        shortLabel: 'LV',
        dotColor: Color(0xFF9333EA),
      );
    case 'holiday':
      return const _DayVisualStyle(
        bgColor: Color(0xFFF0F9FF),
        borderColor: Color(0xFFBAE6FD),
        textColor: Color(0xFF075985),
        shortLabel: 'H',
        dotColor: Color(0xFF0284C7),
      );
    case 'weekend':
      return const _DayVisualStyle(
        bgColor: Color(0xFFF8FAFC),
        borderColor: Color(0xFFE2E8F0),
        textColor: Color(0xFF64748B),
        shortLabel: 'OFF',
      );
    case 'not_employed':
      return const _DayVisualStyle(
        bgColor: Color(0xFFF8FAFC),
        borderColor: Color(0xFFF1F5F9),
        textColor: Color(0xFFCBD5E1),
        shortLabel: '—',
      );
    default:
      return const _DayVisualStyle(
        bgColor: Colors.white,
        borderColor: Color(0xFFE2E8F0),
        textColor: Color(0xFF334155),
        shortLabel: '',
      );
  }
}

class _DayDetailCard extends StatelessWidget {
  const _DayDetailCard({
    required this.day,
    required this.s,
    this.matchingRecord,
  });

  final AttendanceCalendarDayEntity day;
  final AttendanceEntity? matchingRecord;
  final AppStrings s;

  String _fmtIsoTime(String? iso) {
    if (iso == null || iso.isEmpty) return '--:--';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return DateFormat('HH:mm').format(dt.toLocal());
  }

  void _showSelfieModal(BuildContext context, String photoUrl) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.network(
                photoUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      s.unableToOpenFileMsg,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: IconButton(
                style: IconButton.styleFrom(backgroundColor: Colors.black54),
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final parsedDate = DateTime.tryParse(day.date);
    final prettyDate = parsedDate != null
        ? DateFormat('EEEE, MMM d, yyyy').format(parsedDate)
        : day.date;
    final style = _dayVisual(day);
    final photoUrl = day.checkInPhotoUrl ?? matchingRecord?.checkInPhotoUrl;
    final auditNote = day.auditNote ?? matchingRecord?.auditNote;
    final isFlagged = (day.selfieStatus == 'flagged') ||
        (matchingRecord?.selfieStatus == 'flagged');

    final statusTitle = day.rawStatus == 'half_day' || day.status == 'half_day'
        ? s.halfDay
        : switch (day.status) {
            'present' => s.presentCountLabel,
            'late' => '${s.lateCountLabel} (${day.lateMinutes}m)',
            'absent' => s.absentCountLabel,
            'leave' =>
              '${s.leaveDayPrefix}${day.leaveType != null ? ' (${day.leaveType})' : ''}',
            'holiday' => day.holidayTitle ?? s.holidayLabel,
            'weekend' => s.offDayLabel,
            'not_employed' => s.notEmployedLabel,
            _ => s.upcomingLabel,
          };

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    prettyDate,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.end,
                    children: [
                      if (isFlagged)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.dangerLight,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.dangerBorder),
                          ),
                          child: Text(
                            s.flaggedBadge,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.dangerDark,
                            ),
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: style.bgColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: style.borderColor),
                        ),
                        child: Text(
                          statusTitle,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: style.textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (day.checkInTime != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${s.checkInTimeLabel} / ${s.checkOutTimeLabel}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_fmtIsoTime(day.checkInTime)} → ${_fmtIsoTime(day.checkOutTime)}',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          s.workTimeLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Text(
                          s.formatWorkDuration(day.workMinutes),
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.emerald,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (day.fieldWorkRemark != null &&
                  day.fieldWorkRemark!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  '${s.fieldWorkNoteLabel}: ${day.fieldWorkRemark}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              if (auditNote != null && auditNote.isNotEmpty) ...[
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isFlagged ? AppColors.dangerLight : AppColors.amberBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${s.auditNoteLabel}: $auditNote',
                    style: TextStyle(
                      fontSize: 12,
                      color: isFlagged ? AppColors.dangerDark : AppColors.amberDark,
                    ),
                  ),
                ),
              ],
              if (photoUrl != null && photoUrl.isNotEmpty) ...[
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _showSelfieModal(context, photoUrl),
                    icon: const Icon(
                      Icons.photo_camera_front_outlined,
                      size: 16,
                      color: AppColors.emerald,
                    ),
                    label: Text(
                      s.viewSelfieBtn,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.emerald,
                      ),
                    ),
                  ),
                ),
              ],
            ] else
              Text(
                day.holidayTitle ??
                    (day.status == 'absent'
                        ? s.absentDayDesc
                        : day.status == 'weekend'
                            ? s.offDayDesc
                            : day.status == 'leave'
                                ? s.leaveDayDesc
                                : s.noAttendanceForDay),
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ViewTabButton extends StatelessWidget {
  const _ViewTabButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? const Color(0xFF059669) : const Color(0xFF64748B),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  color: active
                      ? const Color(0xFF0F172A)
                      : const Color(0xFF475569),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
    required this.value,
    required this.color,
    required this.bgColor,
  });

  final String label;
  final String value;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10.5, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: Color(0xFF475569)),
        ),
      ],
    );
  }
}
