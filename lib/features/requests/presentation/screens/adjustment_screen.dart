import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/locale_provider.dart';
import '../providers/requests_provider.dart';

class AdjustmentScreen extends ConsumerWidget {
  const AdjustmentScreen({super.key});

  Future<void> _openForm(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _AdjustmentFormSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);
    final adjAsync = ref.watch(adjustmentProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(s.adjustmentTitle),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        backgroundColor: const Color(0xFF059669),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit_calendar_rounded),
        label: Text(s.applyAdjustment),
      ),
      body: adjAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (state) {
          if (state.items.isEmpty) {
            return Center(
              child: Text(
                s.noAdjustmentsYet,
                style: const TextStyle(color: Color(0xFF64748B)),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.refresh(adjustmentProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: state.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final adj = state.items[idx];
                final isApproved = adj.status == 'approved';
                final isRejected = adj.status == 'rejected';
                final inTime = adj.requestedCheckIn != null
                    ? DateFormat('HH:mm').format(
                        DateTime.parse(adj.requestedCheckIn!).toLocal(),
                      )
                    : '—';
                final outTime = adj.requestedCheckOut != null
                    ? DateFormat('HH:mm').format(
                        DateTime.parse(adj.requestedCheckOut!).toLocal(),
                      )
                    : '—';

                return Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              adj.date,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14.5,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isApproved
                                    ? const Color(0xFFD1FAE5)
                                    : isRejected
                                        ? const Color(0xFFFEE2E2)
                                        : const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                s.statusLabel(adj.status),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isApproved
                                      ? const Color(0xFF065F46)
                                      : isRejected
                                          ? const Color(0xFF991B1B)
                                          : const Color(0xFF92400E),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${s.checkInTimeLabel}: $inTime  •  ${s.checkOutTimeLabel}: $outTime',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12.5,
                            color: Color(0xFF059669),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          adj.reason,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _AdjustmentFormSheet extends ConsumerStatefulWidget {
  const _AdjustmentFormSheet();

  @override
  ConsumerState<_AdjustmentFormSheet> createState() => _AdjustmentFormSheetState();
}

class _AdjustmentFormSheetState extends ConsumerState<_AdjustmentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reasonCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  TimeOfDay _checkIn = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _checkOut = const TimeOfDay(hour: 17, minute: 0);

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  String _fmtTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(adjustmentProvider.notifier).submit(
          date: DateFormat('yyyy-MM-dd').format(_date),
          requestedCheckIn: _fmtTime(_checkIn),
          requestedCheckOut: _fmtTime(_checkOut),
          reason: _reasonCtrl.text.trim(),
        );
    if (ok && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);
    final adjState =
        ref.watch(adjustmentProvider).asData?.value ?? const AdjustmentState();

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.applyAdjustment,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 14),
            if (adjState.errorMessage != null) ...[
              Text(
                adjState.errorMessage!,
                style: const TextStyle(color: Color(0xFFDC2626), fontSize: 13),
              ),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime.now().subtract(const Duration(days: 60)),
                  lastDate: DateTime.now(),
                );
                if (picked != null) setState(() => _date = picked);
              },
              icon: const Icon(Icons.calendar_today_outlined, size: 18),
              label: Text(
                '${s.dateLabel}: ${DateFormat('yyyy-MM-dd').format(_date)}',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: _checkIn,
                      );
                      if (t != null) setState(() => _checkIn = t);
                    },
                    child: Text('${s.reqCheckInLabel}: ${_fmtTime(_checkIn)}'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: _checkOut,
                      );
                      if (t != null) setState(() => _checkOut = t);
                    },
                    child: Text('${s.reqCheckOutLabel}: ${_fmtTime(_checkOut)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _reasonCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: s.reasonLabel,
                border: const OutlineInputBorder(),
              ),
              validator: (val) =>
                  val == null || val.trim().isEmpty ? s.enterReason : null,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: adjState.isSubmitting ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(adjState.isSubmitting ? s.submitting : s.submit),
            ),
          ],
        ),
      ),
    );
  }
}
