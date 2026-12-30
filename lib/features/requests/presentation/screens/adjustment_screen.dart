import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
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

  String _safeFmtTime(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    final parsed = DateTime.tryParse(raw);
    if (parsed != null) {
      return DateFormat('HH:mm').format(parsed.toLocal());
    }
    return raw.length >= 5 ? raw.substring(0, 5) : raw;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);
    final adjAsync = ref.watch(adjustmentProvider);
    final user = ref.watch(authProvider).asData?.value.user;
    final canRequest = (user?.isActive ?? true) &&
        user?.todaySchedule?.status != 'not_employed';

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(s.adjustmentTitle),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      floatingActionButton: canRequest
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(context),
              backgroundColor: AppColors.emerald,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.edit_calendar_rounded),
              label: Text(s.applyAdjustment),
            )
          : null,
      body: adjAsync.when(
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
                  onPressed: () => ref.invalidate(adjustmentProvider),
                  child: Text(s.retryBtn),
                ),
              ],
            ),
          ),
        ),
        data: (state) {
          if (state.items.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => ref.refresh(adjustmentProvider.future),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 80),
                  if (state.errorMessage != null) ...[
                    Text(
                      state.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.danger),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.emerald,
                        ),
                        onPressed: () => ref.invalidate(adjustmentProvider),
                        child: Text(s.retryBtn),
                      ),
                    ),
                  ] else
                    Center(
                      child: Text(
                        s.noAdjustmentsYet,
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.refresh(adjustmentProvider.future),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: state.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final adj = state.items[idx];
                final isApproved = adj.status == 'approved';
                final isRejected = adj.status == 'rejected';
                final isPendingManager = adj.status == 'pending_manager';
                final inTime = _safeFmtTime(adj.requestedCheckIn);
                final outTime = _safeFmtTime(adj.requestedCheckOut);

                return Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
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
                                adj.date,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14.5,
                                  color: AppColors.textHeading,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isApproved
                                    ? AppColors.emeraldLight
                                    : isRejected
                                        ? AppColors.dangerLight
                                        : isPendingManager
                                            ? AppColors.infoLight
                                            : AppColors.amberLight,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                s.statusLabel(adj.status),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isApproved
                                      ? AppColors.emeraldDeep
                                      : isRejected
                                          ? AppColors.dangerDark
                                          : isPendingManager
                                              ? AppColors.infoDark
                                              : AppColors.amberDark,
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
                            color: AppColors.emerald,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          adj.reason,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (adj.rejectionNote != null &&
                            adj.rejectionNote!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.dangerLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${s.rejectionNoteLabel}: ${adj.rejectionNote}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.dangerDark,
                              ),
                            ),
                          ),
                        ],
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
  bool _includeCheckIn = true;
  bool _includeCheckOut = true;
  TimeOfDay _checkIn = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _checkOut = const TimeOfDay(hour: 17, minute: 0);
  String? _localError;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  String _fmtTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _submit(AppStrings s) async {
    if (!_formKey.currentState!.validate()) return;
    if (!_includeCheckIn && !_includeCheckOut) {
      setState(() => _localError = s.selectAtLeastOneTimeError);
      return;
    }
    setState(() => _localError = null);

    final ok = await ref.read(adjustmentProvider.notifier).submit(
          date: DateFormat('yyyy-MM-dd').format(_date),
          requestedCheckIn: _includeCheckIn ? _fmtTime(_checkIn) : null,
          requestedCheckOut: _includeCheckOut ? _fmtTime(_checkOut) : null,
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

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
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
                  color: AppColors.textHeading,
                ),
              ),
              const SizedBox(height: 14),
              if (adjState.errorMessage != null) ...[
                Text(
                  adjState.errorMessage!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 13),
                ),
                const SizedBox(height: 8),
              ],
              if (_localError != null) ...[
                Text(
                  _localError!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 13),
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
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.emerald,
                value: _includeCheckIn,
                onChanged: (v) => setState(() {
                  _includeCheckIn = v ?? false;
                  _localError = null;
                }),
                title: Text(
                  s.includeCheckInToggle,
                  style: const TextStyle(fontSize: 13.5),
                ),
                secondary: TextButton(
                  onPressed: !_includeCheckIn
                      ? null
                      : () async {
                          final t = await showTimePicker(
                            context: context,
                            initialTime: _checkIn,
                          );
                          if (t != null) setState(() => _checkIn = t);
                        },
                  child: Text(
                    _fmtTime(_checkIn),
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.emerald,
                value: _includeCheckOut,
                onChanged: (v) => setState(() {
                  _includeCheckOut = v ?? false;
                  _localError = null;
                }),
                title: Text(
                  s.includeCheckOutToggle,
                  style: const TextStyle(fontSize: 13.5),
                ),
                secondary: TextButton(
                  onPressed: !_includeCheckOut
                      ? null
                      : () async {
                          final t = await showTimePicker(
                            context: context,
                            initialTime: _checkOut,
                          );
                          if (t != null) setState(() => _checkOut = t);
                        },
                  child: Text(
                    _fmtTime(_checkOut),
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _reasonCtrl,
                maxLines: 3,
                maxLength: 1000,
                decoration: InputDecoration(
                  labelText: s.reasonLabel,
                  border: const OutlineInputBorder(),
                ),
                validator: (val) =>
                    val == null || val.trim().isEmpty ? s.enterReason : null,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: adjState.isSubmitting ? null : () => _submit(s),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(adjState.isSubmitting ? s.submitting : s.submit),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
