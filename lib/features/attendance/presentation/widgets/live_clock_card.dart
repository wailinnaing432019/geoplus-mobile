import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../auth/domain/entities/shift_entity.dart';
import '../../../auth/domain/entities/user_entity.dart';

class LiveClockCard extends ConsumerStatefulWidget {
  const LiveClockCard({
    super.key,
    required this.employeeName,
    this.shift,
    this.todaySchedule,
  });

  final String employeeName;
  final ShiftEntity? shift;
  final TodayScheduleEntity? todaySchedule;

  @override
  ConsumerState<LiveClockCard> createState() => _LiveClockCardState();
}

class _LiveClockCardState extends ConsumerState<LiveClockCard> {
  late DateTime _now;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);
    final timeStr = DateFormat('HH:mm:ss').format(_now);
    final dateStr = DateFormat('EEEE, MMM d, y').format(_now);
    final shift = widget.shift;
    final todaySchedule = widget.todaySchedule;

    String scheduleText;
    if (todaySchedule != null) {
      if (todaySchedule.startTime != null && todaySchedule.endTime != null) {
        final st = todaySchedule.startTime!.length >= 5
            ? todaySchedule.startTime!.substring(0, 5)
            : todaySchedule.startTime!;
        final et = todaySchedule.endTime!.length >= 5
            ? todaySchedule.endTime!.substring(0, 5)
            : todaySchedule.endTime!;
        scheduleText = '${todaySchedule.label} ($st - $et)';
      } else {
        scheduleText = todaySchedule.label;
      }
    } else if (shift != null) {
      final st = shift.startTime.length >= 5
          ? shift.startTime.substring(0, 5)
          : shift.startTime;
      final et = shift.endTime.length >= 5
          ? shift.endTime.substring(0, 5)
          : shift.endTime;
      scheduleText = '${shift.name} ($st - $et)';
    } else {
      scheduleText = s.noShiftAssigned;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF059669), Color(0xFF047857)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.helloGreeting(widget.employeeName),
            style: const TextStyle(
              color: Color(0xFFD1FAE5),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            timeStr,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          Text(
            dateStr,
            style: const TextStyle(color: Color(0xFFA7F3D0), fontSize: 13),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.schedule_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    scheduleText,
                    style: const TextStyle(color: Colors.white, fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
