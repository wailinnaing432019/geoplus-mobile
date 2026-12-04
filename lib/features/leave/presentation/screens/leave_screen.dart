import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/leave_provider.dart';

class LeaveScreen extends ConsumerWidget {
  const LeaveScreen({super.key});

  Future<void> _openLeaveForm(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _LeaveRequestSheet(),
    );
  }

  String _leaveTypeText(String type, AppStrings s) {
    switch (type.toLowerCase()) {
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

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(s.leaveRequestsTitle),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openLeaveForm(context),
        backgroundColor: const Color(0xFF059669),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(s.applyLeaveBtn),
      ),
      body: leaveAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (state) {
          final balance = state.balances ?? user?.leaveBalances;

          return RefreshIndicator(
            onRefresh: () => ref.refresh(leaveProvider.future),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              children: [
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
                        style: const TextStyle(color: Color(0xFF64748B)),
                      ),
                    ),
                  )
                else
                  ...state.leaves.map((leave) {
                    final isApproved = leave.status == 'approved';
                    final isRejected = leave.status == 'rejected';

                    final bg = isApproved
                        ? const Color(0xFFD1FAE5)
                        : isRejected
                            ? const Color(0xFFFEE2E2)
                            : const Color(0xFFFEF3C7);
                    final fg = isApproved
                        ? const Color(0xFF065F46)
                        : isRejected
                            ? const Color(0xFF991B1B)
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
                                      _leaveTypeText(leave.leaveType, s),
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
                  color: Color(0xFF059669),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  '${s.leaveBalanceTitle} (${balance.year})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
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
  const _LeaveRequestSheet();

  @override
  ConsumerState<_LeaveRequestSheet> createState() => _LeaveRequestSheetState();
}

class _LeaveRequestSheetState extends ConsumerState<_LeaveRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  String _leaveType = 'casual';
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 7)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;

    setState(() {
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final fmt = DateFormat('yyyy-MM-dd');

    final ok = await ref.read(leaveProvider.notifier).submitLeave(
          leaveType: _leaveType,
          startDate: fmt.format(_startDate),
          endDate: fmt.format(_endDate),
          reason: _reasonController.text.trim(),
        );

    if (ok && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final leaveState = ref.watch(leaveProvider).asData?.value ?? const LeaveState();
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);
    final fmt = DateFormat('yyyy-MM-dd');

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
              s.submitLeaveTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 16),
            if (leaveState.errorMessage != null) ...[
              Text(
                leaveState.errorMessage!,
                style: const TextStyle(color: Color(0xFFDC2626), fontSize: 13),
              ),
              const SizedBox(height: 10),
            ],
            DropdownButtonFormField<String>(
              initialValue: _leaveType,
              decoration: InputDecoration(
                labelText: s.leaveTypeLabel,
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(value: 'casual', child: Text(s.casualLeave)),
                DropdownMenuItem(value: 'medical', child: Text(s.medicalLeave)),
                DropdownMenuItem(value: 'unpaid', child: Text(s.unpaidLeave)),
              ],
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
              decoration: InputDecoration(
                labelText: s.reasonLabel,
                border: const OutlineInputBorder(),
              ),
              validator: (val) =>
                  val == null || val.trim().isEmpty ? s.enterReason : null,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: leaveState.isSubmitting ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF059669),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                leaveState.isSubmitting ? s.submitting : s.submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
