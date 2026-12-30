import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/leave_provider.dart';
import '../../domain/entities/leave_request_entity.dart';

class LeaveScreen extends ConsumerWidget {
  const LeaveScreen({super.key});

  Future<void> _openLeaveForm(
    BuildContext context, {
    LeaveRequestEntity? existingLeave,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _LeaveRequestSheet(existingLeave: existingLeave),
    );
  }

  Future<void> _confirmCancelLeave(
    BuildContext context,
    WidgetRef ref,
    LeaveRequestEntity leave,
    AppStrings s,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.cancelLeaveConfirmTitle),
        content: Text(s.cancelLeaveConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.deleteBtn),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final err = await ref.read(leaveProvider.notifier).cancelLeave(leave.uuid);
    if (err != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: AppColors.danger),
      );
    }
  }

  String _leaveTypeText(
    String type,
    AppStrings s,
    List<LeaveTypeEntity> companyTypes,
  ) {
    final codeLower = type.toLowerCase();
    for (final lt in companyTypes) {
      if (lt.code.toLowerCase() == codeLower) {
        return lt.name;
      }
    }
    switch (codeLower) {
      case 'casual':
        return s.casualLeave;
      case 'medical':
        return s.medicalLeave;
      case 'unpaid':
        return s.unpaidLeave;
      default:
        return type;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaveAsync = ref.watch(leaveProvider);
    final user = ref.watch(authProvider).asData?.value.user;
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);
    final canRequest = (user?.isActive ?? true) &&
        user?.todaySchedule?.status != 'not_employed';

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(s.leaveRequestsTitle),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      floatingActionButton: canRequest
          ? FloatingActionButton.extended(
              onPressed: () => _openLeaveForm(context),
              backgroundColor: AppColors.emerald,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(s.applyLeaveBtn),
            )
          : null,
      body: leaveAsync.when(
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
                  onPressed: () => ref.invalidate(leaveProvider),
                  child: Text(s.retryBtn),
                ),
              ],
            ),
          ),
        ),
        data: (state) {
          final balance = state.balances ?? user?.leaveBalances;

          return RefreshIndicator(
            onRefresh: () => ref.refresh(leaveProvider.future),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              children: [
                if (state.errorMessage != null) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.dangerLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.dangerBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.danger),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            state.errorMessage!,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.dangerDark,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => ref.invalidate(leaveProvider),
                          child: Text(s.retryBtn),
                        ),
                      ],
                    ),
                  ),
                ],
                if (balance != null) ...[
                  _LeaveBalanceCard(balance: balance, s: s),
                  const SizedBox(height: 16),
                ],
                if (state.leaves.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: Text(
                        s.noLeavesYet,
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  )
                else
                  ...state.leaves.map((leave) {
                    final isApproved = leave.status == 'approved';
                    final isRejected = leave.status == 'rejected';
                    final isPendingManager = leave.status == 'pending_manager';

                    final bg = isApproved
                        ? const Color(0xFFD1FAE5)
                        : isRejected
                            ? const Color(0xFFFEE2E2)
                            : isPendingManager
                                ? const Color(0xFFE0F2FE)
                                : const Color(0xFFFEF3C7);
                    final fg = isApproved
                        ? const Color(0xFF065F46)
                        : isRejected
                            ? const Color(0xFF991B1B)
                            : isPendingManager
                                ? const Color(0xFF0369A1)
                                : const Color(0xFF92400E);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      _leaveTypeText(
                                        leave.leaveType,
                                        s,
                                        state.leaveTypes,
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14.5,
                                        color: Color(0xFF1E293B),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: bg,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      s.statusLabel(leave.status),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: fg,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${leave.startDate} → ${leave.endDate}',
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12.5,
                                  color: Color(0xFF475569),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                leave.reason,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF475569),
                                ),
                              ),
                              if (canRequest &&
                                  (leave.status == 'pending' ||
                                      leave.status == 'pending_manager')) ...[
                                const SizedBox(height: 10),
                                const Divider(height: 1),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton.icon(
                                      onPressed: state.isSubmitting
                                          ? null
                                          : () => _openLeaveForm(
                                                context,
                                                existingLeave: leave,
                                              ),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 16,
                                        color: AppColors.emerald,
                                      ),
                                      label: Text(
                                        s.editBtn,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.emerald,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    TextButton.icon(
                                      onPressed: state.isSubmitting
                                          ? null
                                          : () => _confirmCancelLeave(
                                                context,
                                                ref,
                                                leave,
                                                s,
                                              ),
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 16,
                                        color: AppColors.danger,
                                      ),
                                      label: Text(
                                        s.deleteBtn,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.danger,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LeaveBalanceCard extends StatelessWidget {
  const _LeaveBalanceCard({required this.balance, required this.s});

  final LeaveBalanceEntity balance;
  final AppStrings s;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFA7F3D0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.emerald,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${s.leaveBalanceTitle} (${balance.year})',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14.5,
                      color: AppColors.textHeading,
                    ),
                  ),
                ),
                if (balance.unpaidUsed > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      s.unpaidDaysUsedText(balance.unpaidUsed),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            if (balance.customBalances.isNotEmpty)
              LayoutBuilder(
                builder: (context, constraints) {
                  final boxWidth = (constraints.maxWidth - 10) / 2;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: balance.customBalances.map((cb) {
                      return SizedBox(
                        width: boxWidth,
                        child: _BalanceBox(
                          title: cb.name,
                          remaining: cb.remaining,
                          quota: cb.quota,
                          subtitle: cb.isPaid
                              ? s.leaveRemainingText(cb.remaining, cb.quota)
                              : s.unpaidDaysUsedText(cb.used),
                        ),
                      );
                    }).toList(),
                  );
                },
              )
            else
              Row(
                children: [
                  Expanded(
                    child: _BalanceBox(
                      title: s.casualLeave,
                      remaining: balance.casualRemaining,
                      quota: balance.casualQuota,
                      subtitle: s.leaveRemainingText(
                        balance.casualRemaining,
                        balance.casualQuota,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _BalanceBox(
                      title: s.medicalLeave,
                      remaining: balance.medicalRemaining,
                      quota: balance.medicalQuota,
                      subtitle: s.leaveRemainingText(
                        balance.medicalRemaining,
                        balance.medicalQuota,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _BalanceBox extends StatelessWidget {
  const _BalanceBox({
    required this.title,
    required this.remaining,
    required this.quota,
    required this.subtitle,
  });

  final String title;
  final int remaining;
  final int quota;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF065F46),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$remaining',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF059669),
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF047857),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaveRequestSheet extends ConsumerStatefulWidget {
  const _LeaveRequestSheet({this.existingLeave});

  final LeaveRequestEntity? existingLeave;

  @override
  ConsumerState<_LeaveRequestSheet> createState() => _LeaveRequestSheetState();
}

class _LeaveRequestSheetState extends ConsumerState<_LeaveRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _reasonController;
  late String _leaveType;
  late DateTime _startDate;
  late DateTime _endDate;
  String? _dateError;

  bool get _isEditing => widget.existingLeave != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingLeave;
    _reasonController = TextEditingController(text: existing?.reason ?? '');
    _leaveType = existing?.leaveType ?? 'casual';
    _startDate = (existing != null ? DateTime.tryParse(existing.startDate) : null) ??
        DateTime.now();
    _endDate = (existing != null ? DateTime.tryParse(existing.endDate) : null) ??
        _startDate;
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final minDate = isStart
        ? DateTime.now().subtract(const Duration(days: 7))
        : _startDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(minDate) ? minDate : initial,
      firstDate: minDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;

    setState(() {
      _dateError = null;
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(picked)) {
          _endDate = picked;
        }
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _submit(AppStrings s) async {
    if (!_formKey.currentState!.validate()) return;
    final startOnly = DateTime(_startDate.year, _startDate.month, _startDate.day);
    final endOnly = DateTime(_endDate.year, _endDate.month, _endDate.day);
    if (endOnly.isBefore(startOnly)) {
      setState(() => _dateError = s.endDateBeforeStartError);
      return;
    }

    final fmt = DateFormat('yyyy-MM-dd');
    final leaveState =
        ref.read(leaveProvider).asData?.value ?? const LeaveState();
    final effectiveType = _resolveEffectiveLeaveType(leaveState.leaveTypes);

    final bool ok;
    if (_isEditing) {
      ok = await ref.read(leaveProvider.notifier).updateLeave(
            uuid: widget.existingLeave!.uuid,
            leaveType: effectiveType,
            startDate: fmt.format(_startDate),
            endDate: fmt.format(_endDate),
            reason: _reasonController.text.trim(),
          );
    } else {
      ok = await ref.read(leaveProvider.notifier).submitLeave(
            leaveType: effectiveType,
            startDate: fmt.format(_startDate),
            endDate: fmt.format(_endDate),
            reason: _reasonController.text.trim(),
          );
    }

    if (ok && mounted) {
      Navigator.of(context).pop();
    }
  }

  List<DropdownMenuItem<String>> _buildDropdownItems(
    List<LeaveTypeEntity> companyTypes,
    AppStrings s,
  ) {
    if (companyTypes.isEmpty) {
      return [
        DropdownMenuItem(value: 'casual', child: Text(s.casualLeave)),
        DropdownMenuItem(value: 'medical', child: Text(s.medicalLeave)),
        DropdownMenuItem(value: 'unpaid', child: Text(s.unpaidLeave)),
      ];
    }

    final items = companyTypes
        .map(
          (lt) => DropdownMenuItem<String>(
            value: lt.code,
            child: Text(
              lt.isPaid ? lt.name : '${lt.name} (${s.unpaidTag})',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        )
        .toList();

    final hasUnpaid = companyTypes.any((lt) => lt.code.toLowerCase() == 'unpaid');
    if (!hasUnpaid) {
      items.add(
        DropdownMenuItem<String>(
          value: 'unpaid',
          child: Text(s.unpaidLeave),
        ),
      );
    }
    return items;
  }

  String _resolveEffectiveLeaveType(List<LeaveTypeEntity> companyTypes) {
    if (companyTypes.isEmpty) return _leaveType;
    final lower = _leaveType.toLowerCase();
    for (final lt in companyTypes) {
      if (lt.code.toLowerCase() == lower) {
        return lt.code;
      }
    }
    if (lower == 'unpaid') return 'unpaid';
    return companyTypes.first.code;
  }

  @override
  Widget build(BuildContext context) {
    final leaveState = ref.watch(leaveProvider).asData?.value ?? const LeaveState();
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);
    final fmt = DateFormat('yyyy-MM-dd');
    final companyTypes = leaveState.leaveTypes;
    final selectedType = _resolveEffectiveLeaveType(companyTypes);
    final dropdownItems = _buildDropdownItems(companyTypes, s);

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
                _isEditing ? s.updateLeaveTitle : s.submitLeaveTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textHeading,
                ),
              ),
              const SizedBox(height: 16),
              if (leaveState.errorMessage != null) ...[
                Text(
                  leaveState.errorMessage!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 13),
                ),
                const SizedBox(height: 10),
              ],
              if (_dateError != null) ...[
                Text(
                  _dateError!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 13),
                ),
                const SizedBox(height: 10),
              ],
              DropdownButtonFormField<String>(
                key: ValueKey(selectedType),
                initialValue: selectedType,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: s.leaveTypeLabel,
                  border: const OutlineInputBorder(),
                ),
                items: dropdownItems,
                onChanged: (val) {
                  if (val != null) setState(() => _leaveType = val);
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(isStart: true),
                      icon: const Icon(Icons.date_range_outlined, size: 18),
                      label: Text('${s.fromLabel}: ${fmt.format(_startDate)}'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(isStart: false),
                      icon: const Icon(Icons.date_range_outlined, size: 18),
                      label: Text('${s.toLabel}: ${fmt.format(_endDate)}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _reasonController,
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
                onPressed: leaveState.isSubmitting ? null : () => _submit(s),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  leaveState.isSubmitting ? s.submitting : s.submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
