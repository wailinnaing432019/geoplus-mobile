class PayslipModel {
  const PayslipModel({
    required this.uuid,
    required this.month,
    required this.periodStart,
    required this.periodEnd,
    required this.currency,
    required this.presentDays,
    required this.lateDays,
    required this.leaveDays,
    required this.absentDays,
    this.payableDays = 0,
    this.scheduledWorkingDays = 0,
    this.adjustmentItems = const [],
    required this.overtimeHours,
    required this.baseSalary,
    required this.allowances,
    required this.overtimePay,
    required this.bonus,
    required this.lateDeduction,
    required this.absentDeduction,
    required this.otherDeduction,
    required this.ssbAmount,
    required this.taxAmount,
    required this.grossPay,
    required this.totalDeductions,
    required this.netPay,
    required this.status,
    this.periodLabel,
    this.note,
  });

  final String uuid;
  final String month;
  final String periodStart;
  final String periodEnd;
  final String? periodLabel;
  final String currency;
  final int presentDays;
  final int lateDays;
  final int leaveDays;
  final int absentDays;
  final double payableDays;
  final int scheduledWorkingDays;
  final List<Map<String, dynamic>> adjustmentItems;
  final double overtimeHours;
  final double baseSalary;
  final double allowances;
  final double overtimePay;
  final double bonus;
  final double lateDeduction;
  final double absentDeduction;
  final double otherDeduction;
  final double ssbAmount;
  final double taxAmount;
  final double grossPay;
  final double totalDeductions;
  final double netPay;
  final String status;
  final String? note;

  factory PayslipModel.fromJson(Map<String, dynamic> json) {
    return PayslipModel(
      uuid: (json['uuid'] as String?) ?? '',
      month: (json['month'] as String?) ?? '',
      periodStart: (json['period_start'] as String?) ?? '',
      periodEnd: (json['period_end'] as String?) ?? '',
      periodLabel: json['period_label'] as String?,
      currency: (json['currency'] as String?) ?? 'MMK',
      presentDays: (json['present_days'] as num?)?.toInt() ?? 0,
      lateDays: (json['late_days'] as num?)?.toInt() ?? 0,
      leaveDays: (json['leave_days'] as num?)?.toInt() ?? 0,
      absentDays: (json['absent_days'] as num?)?.toInt() ?? 0,
      payableDays: (json['payable_days'] as num?)?.toDouble() ?? 0.0,
      scheduledWorkingDays: (json['scheduled_working_days'] as num?)?.toInt() ?? 0,
      adjustmentItems: (json['adjustment_items'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList(),
      overtimeHours: (json['overtime_hours'] as num?)?.toDouble() ?? 0.0,
      baseSalary: (json['base_salary'] as num?)?.toDouble() ?? 0.0,
      allowances: (json['allowances'] as num?)?.toDouble() ?? 0.0,
      overtimePay: (json['overtime_pay'] as num?)?.toDouble() ?? 0.0,
      bonus: (json['bonus'] as num?)?.toDouble() ?? 0.0,
      lateDeduction: (json['late_deduction'] as num?)?.toDouble() ?? 0.0,
      absentDeduction: (json['absent_deduction'] as num?)?.toDouble() ?? 0.0,
      otherDeduction: (json['other_deduction'] as num?)?.toDouble() ?? 0.0,
      ssbAmount: (json['ssb_amount'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0.0,
      grossPay: (json['gross_pay'] as num?)?.toDouble() ?? 0.0,
      totalDeductions: (json['total_deductions'] as num?)?.toDouble() ?? 0.0,
      netPay: (json['net_pay'] as num?)?.toDouble() ?? 0.0,
      status: (json['status'] as String?) ?? 'published',
      note: json['note'] as String?,
    );
  }
}
