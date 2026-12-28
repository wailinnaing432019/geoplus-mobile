import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/payslip_model.dart';

final myPayslipsProvider = FutureProvider<List<PayslipModel>>((ref) async {
  final dio = ref.watch(dioClientProvider);
  final res = await dio.get(ApiEndpoints.myPayslips);
  final envelope = res.data as Map<String, dynamic>;
  final list = envelope['data'] as List<dynamic>? ?? const [];
  return list
      .whereType<Map<String, dynamic>>()
      .map(PayslipModel.fromJson)
      .toList();
});

class MyPayslipsScreen extends ConsumerStatefulWidget {
  const MyPayslipsScreen({super.key});

  @override
  ConsumerState<MyPayslipsScreen> createState() => _MyPayslipsScreenState();
}

class _MyPayslipsScreenState extends ConsumerState<MyPayslipsScreen> {
  bool _showAmounts = false;
  String? _openingUuid;

  String _fmt(double amount, String currency) {
    if (!_showAmounts) return '•••••• $currency';
    return '${NumberFormat('#,##0').format(amount)} $currency';
  }

  Future<void> _openPrintablePayslip(PayslipModel slip, AppStrings s) async {
    setState(() => _openingUuid = slip.uuid);
    try {
      final dio = ref.read(dioClientProvider);
      final res = await dio.get(
        '/payslips/${slip.uuid}/printable',
        responseType: ResponseType.plain,
      );
      final html = res.data?.toString() ?? '';
      if (html.isEmpty) {
        throw const FormatException('Empty payslip');
      }
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}${Platform.pathSeparator}payslip-${slip.uuid}.html');
      await file.writeAsString(html);
      final result = await OpenFilex.open(file.path, type: 'text/html');
      if (result.type != ResultType.done && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.unableToOpenFileMsg),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.unableToOpenFileMsg),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _openingUuid = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final payslipsAsync = ref.watch(myPayslipsProvider);
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(s.myPayslipsTitle),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _showAmounts = !_showAmounts),
            icon: Icon(
              _showAmounts
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 18,
              color: AppColors.emerald,
            ),
            label: Text(
              _showAmounts ? s.hideAmountsLabel : s.showAmountsLabel,
              style: const TextStyle(
                color: AppColors.emerald,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: payslipsAsync.when(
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
                  onPressed: () => ref.invalidate(myPayslipsProvider),
                  child: Text(s.retryBtn),
                ),
              ],
            ),
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => ref.refresh(myPayslipsProvider.future),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 80),
                  const Icon(
                    Icons.payments_outlined,
                    size: 42,
                    color: AppColors.textSubtle,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.noPayslipsYet,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.refresh(myPayslipsProvider.future),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, index) {
                final slip = items[index];
                final isPaid = slip.status == 'paid';
                final busy = _openingUuid == slip.uuid;

                return Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppColors.border),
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    slip.month,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    slip.periodLabel ??
                                        '${slip.periodStart} – ${slip.periodEnd}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isPaid
                                    ? AppColors.emeraldLight
                                    : AppColors.infoLight,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                slip.status.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: isPaid
                                      ? AppColors.emerald
                                      : AppColors.infoDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.emeraldLight,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.emeraldBorder,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.netPayLabel,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.emeraldDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _fmt(slip.netPay, slip.currency),
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.emerald,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _LineRow(
                          label: s.baseAndAllowancesLabel,
                          value: _fmt(
                            slip.baseSalary + slip.allowances,
                            slip.currency,
                          ),
                        ),
                        _LineRow(
                          label: s.otAndBonusLabel(slip.overtimeHours),
                          value:
                              '+${_fmt(slip.overtimePay + slip.bonus, slip.currency)}',
                        ),
                        _LineRow(
                          label: s.grossPayLabel,
                          value: _fmt(slip.grossPay, slip.currency),
                        ),
                        if (slip.lateDeduction > 0)
                          _LineRow(
                            label: s.lateDeductionLabel,
                            value: '-${_fmt(slip.lateDeduction, slip.currency)}',
                            isNegative: true,
                          ),
                        if (slip.absentDeduction > 0)
                          _LineRow(
                            label: s.absentDeductionLabel,
                            value: '-${_fmt(slip.absentDeduction, slip.currency)}',
                            isNegative: true,
                          ),
                        if (slip.otherDeduction > 0)
                          _LineRow(
                            label: s.otherDeductionLabel,
                            value: '-${_fmt(slip.otherDeduction, slip.currency)}',
                            isNegative: true,
                          ),
                        if (slip.ssbAmount > 0)
                          _LineRow(
                            label: s.ssbDeductionLabel,
                            value: '-${_fmt(slip.ssbAmount, slip.currency)}',
                            isNegative: true,
                          ),
                        if (slip.taxAmount > 0)
                          _LineRow(
                            label: s.taxDeductionLabel,
                            value: '-${_fmt(slip.taxAmount, slip.currency)}',
                            isNegative: true,
                          ),
                        _LineRow(
                          label: s.totalDeductionsLabel,
                          value:
                              '-${_fmt(slip.totalDeductions, slip.currency)}',
                          isNegative: true,
                        ),
                        if (slip.adjustmentItems.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          ...slip.adjustmentItems.map((item) {
                            final isDed = item['type'] == 'deduction';
                            final amt = (item['amount'] as num?)?.toDouble() ?? 0.0;
                            return _LineRow(
                              label: (item['label'] as String?) ?? 'Adjustment',
                              value: '${isDed ? '-' : '+'}${_fmt(amt, slip.currency)}',
                              isNegative: isDed,
                            );
                          }),
                        ],
                        const Divider(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${slip.payableDays}/${slip.scheduledWorkingDays}d • ${slip.presentDays}P • ${slip.lateDays}L • ${slip.leaveDays}LV • ${slip.absentDays}A',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              onPressed: busy
                                  ? null
                                  : () => _openPrintablePayslip(slip, s),
                              icon: busy
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.print_outlined,
                                      size: 15,
                                      color: AppColors.emerald,
                                    ),
                              label: Text(
                                s.printPayslipBtn,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.emerald,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: AppColors.emeraldBorder,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                minimumSize: const Size(0, 36),
                              ),
                            ),
                          ],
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

class _LineRow extends StatelessWidget {
  const _LineRow({
    required this.label,
    required this.value,
    this.isNegative = false,
  });

  final String label;
  final String value;
  final bool isNegative;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: isNegative ? AppColors.danger : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
