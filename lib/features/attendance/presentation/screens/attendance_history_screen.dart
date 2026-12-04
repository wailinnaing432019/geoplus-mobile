import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/locale_provider.dart';
import '../providers/attendance_provider.dart';

class AttendanceHistoryScreen extends ConsumerWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(attendanceHistoryProvider);
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(s.attendanceHistoryTitle),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (state) {
          final monthLabel = DateFormat('MMMM yyyy')
              .format(DateTime(state.year, state.month, 1));

          return Column(
            children: [
              Container(
                color: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => ref
                              .read(attendanceHistoryProvider.notifier)
                              .changeMonth(-1),
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Text(
                          monthLabel,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        IconButton(
                          onPressed: () => ref
                              .read(attendanceHistoryProvider.notifier)
                              .changeMonth(1),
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
                        const SizedBox(width: 8),
                        _SummaryChip(
                          label: s.lateCountLabel,
                          value: '${state.lateCount}',
                          color: const Color(0xFFD97706),
                          bgColor: const Color(0xFFFFFBEB),
                        ),
                        const SizedBox(width: 8),
                        _SummaryChip(
                          label: s.hoursCountLabel,
                          value: (state.totalWorkMinutes / 60)
                              .toStringAsFixed(1),
                          color: const Color(0xFF0F766E),
                          bgColor: const Color(0xFFF0FDFA),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: state.errorMessage != null
                    ? Center(child: Text(state.errorMessage!))
                    : state.records.isEmpty
                        ? Center(
                            child: Text(
                              s.noHistoryLogs,
                              style: const TextStyle(color: Color(0xFF64748B)),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: state.records.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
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
                                  side: const BorderSide(
                                    color: Color(0xFFE2E8F0),
                                  ),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  title: Text(
                                    item.date,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      '${s.checkInTimeLabel}: ${DateFormat('HH:mm').format(item.checkInTime.toLocal())}'
                                      '  •  ${s.checkOutTimeLabel}: ${item.checkOutTime != null ? DateFormat('HH:mm').format(item.checkOutTime!.toLocal()) : '—'}'
                                      '  •  ${item.workMinutes}m',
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
              ),
            ],
          );
        },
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
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 11.5, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
