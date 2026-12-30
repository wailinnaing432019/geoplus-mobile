import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../attendance/presentation/providers/attendance_provider.dart';
import '../auth/presentation/providers/auth_provider.dart';
import '../leave/presentation/providers/leave_provider.dart';
import '../requests/presentation/providers/requests_provider.dart';

typedef _ManagerQuery = ({String statusFilter, String teamDate});

class _ManagerDashboardData {
  const _ManagerDashboardData({
    required this.teamCount,
    required this.presentToday,
    required this.lateToday,
    required this.onLeaveToday,
    required this.totalPending,
    required this.managedDepartments,
    required this.leaves,
    required this.overtime,
    required this.adjustments,
    required this.attendance,
  });

  final int teamCount;
  final int presentToday;
  final int lateToday;
  final int onLeaveToday;
  final int totalPending;
  final List<String> managedDepartments;
  final List<Map<String, dynamic>> leaves;
  final List<Map<String, dynamic>> overtime;
  final List<Map<String, dynamic>> adjustments;
  final List<Map<String, dynamic>> attendance;
}

final _managerDashboardProvider = FutureProvider.autoDispose
    .family<_ManagerDashboardData, _ManagerQuery>((ref, query) async {
      final dio = ref.watch(dioClientProvider);
      final results = await Future.wait([
        dio.get(ApiEndpoints.managerOverview),
        dio.get(
          ApiEndpoints.managerRequests,
          queryParameters: query.statusFilter.isNotEmpty
              ? {'status': query.statusFilter}
              : null,
        ),
        dio.get(
          ApiEndpoints.managerTeamAttendance,
          queryParameters: {'date': query.teamDate},
        ),
      ]);

      final ov =
          (results[0].data as Map<String, dynamic>)['data']
              as Map<String, dynamic>? ??
          const {};
      final rq =
          (results[1].data as Map<String, dynamic>)['data']
              as Map<String, dynamic>? ??
          const {};
      final att =
          (results[2].data as Map<String, dynamic>)['data']
              as List<dynamic>? ??
          const [];

      return _ManagerDashboardData(
        teamCount: (ov['team_count'] as num?)?.toInt() ?? 0,
        presentToday: (ov['present_today'] as num?)?.toInt() ?? 0,
        lateToday: (ov['late_today'] as num?)?.toInt() ?? 0,
        onLeaveToday: (ov['on_leave_today'] as num?)?.toInt() ?? 0,
        totalPending: (ov['total_pending'] as num?)?.toInt() ?? 0,
        managedDepartments:
            (ov['managed_departments'] as List<dynamic>? ?? const [])
                .map((e) => e.toString())
                .toList(),
        leaves: (rq['leaves'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList(),
        overtime: (rq['overtime_requests'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList(),
        adjustments: (rq['attendance_adjustments'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .toList(),
        attendance: att.whereType<Map<String, dynamic>>().toList(),
      );
    });

class ManagerInboxScreen extends ConsumerStatefulWidget {
  const ManagerInboxScreen({super.key});

  @override
  ConsumerState<ManagerInboxScreen> createState() => _ManagerInboxScreenState();
}

class _ManagerInboxScreenState extends ConsumerState<ManagerInboxScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String? _busyUuid;
  String _statusFilter = '';
  DateTime _teamDate = DateTime.now();

  _ManagerQuery get _currentQuery => (
        statusFilter: _statusFilter,
        teamDate: DateFormat('yyyy-MM-dd').format(_teamDate),
      );

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _decide({
    required String kind,
    required String uuid,
    required bool approve,
    required bool isCompanyAdmin,
    required AppStrings s,
  }) async {
    String? rejectionNote;
    if (!approve) {
      rejectionNote = await _askRejectionNote(s);
      if (rejectionNote == null) return;
    }

    setState(() => _busyUuid = uuid);
    try {
      final dio = ref.read(dioClientProvider);
      final action = approve ? 'approve' : 'reject';
      final endpoint = switch (kind) {
        'leaves' => '${ApiEndpoints.leaves}/$uuid/$action',
        'overtime' => '${ApiEndpoints.overtimeRequests}/$uuid/$action',
        _ => '${ApiEndpoints.attendanceAdjustments}/$uuid/$action',
      };

      await dio.post(
        endpoint,
        data: !approve && rejectionNote != null && rejectionNote.isNotEmpty
            ? {'rejection_note': rejectionNote}
            : null,
      );

      ref.invalidate(_managerDashboardProvider);
      ref.invalidate(leaveProvider);
      ref.invalidate(overtimeProvider);
      ref.invalidate(adjustmentProvider);
      ref.invalidate(attendanceDashboardProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve
                ? s.approvedRequestSnack(isCompanyAdmin)
                : s.rejectedRequestSnack,
          ),
          backgroundColor: approve ? AppColors.emerald : AppColors.danger,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.unexpectedErrorMsg),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _busyUuid = null);
    }
  }

  Future<String?> _askRejectionNote(AppStrings s) async {
    final controller = TextEditingController();
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.rejectBtn),
        content: TextField(
          controller: controller,
          maxLines: 2,
          maxLength: 500,
          decoration: InputDecoration(
            hintText: s.optionalNoteHint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(s.rejectBtn),
          ),
        ],
      ),
    );
    controller.dispose();
    return res;
  }

  String _fmtTime(dynamic raw) {
    if (raw is! String || raw.isEmpty) return '--:--';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw.length >= 5 ? raw.substring(0, 5) : raw;
    return DateFormat('HH:mm').format(dt.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);
    final user = ref.watch(authProvider).asData?.value.user;
    final isCompanyAdmin = user?.role == 'company_admin';
    final query = _currentQuery;
    final dataAsync = ref.watch(_managerDashboardProvider(query));

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(s.managerApprovalsTitle),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.emerald,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.emerald,
          tabs: [
            Tab(text: s.managerTabLeaves),
            Tab(text: s.managerTabOvertime),
            Tab(text: s.managerTabAdjustments),
            Tab(text: s.managerTabTeamToday),
          ],
        ),
      ),
      body: dataAsync.when(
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
                  onPressed: () =>
                      ref.invalidate(_managerDashboardProvider(query)),
                  child: Text(s.retryBtn),
                ),
              ],
            ),
          ),
        ),
        data: (data) => Column(
          children: [
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _MiniStat(
                        label: s.statTeamLabel,
                        value: '${data.teamCount}',
                        color: AppColors.textPrimary,
                      ),
                      _MiniStat(
                        label: s.presentCountLabel,
                        value: '${data.presentToday}',
                        color: AppColors.emerald,
                      ),
                      _MiniStat(
                        label: s.lateCountLabel,
                        value: '${data.lateToday}',
                        color: AppColors.amber,
                      ),
                      _MiniStat(
                        label: s.statPendingLabel,
                        value: '${data.totalPending}',
                        color: AppColors.info,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.emeraldLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.emeraldBorder),
                        ),
                        child: Text(
                          isCompanyAdmin
                              ? s.companyWideScopeLabel
                              : (data.managedDepartments.isNotEmpty
                                  ? '${s.managedDeptsPrefix} ${data.managedDepartments.join(', ')}'
                                  : s.managerApprovalsTitle),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.emeraldDeep,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterPill(
                          label: s.statPendingLabel,
                          active: _statusFilter.isEmpty,
                          onTap: () => setState(() => _statusFilter = ''),
                        ),
                        const SizedBox(width: 6),
                        _FilterPill(
                          label: s.approved,
                          active: _statusFilter == 'approved',
                          onTap: () =>
                              setState(() => _statusFilter = 'approved'),
                        ),
                        const SizedBox(width: 6),
                        _FilterPill(
                          label: s.rejected,
                          active: _statusFilter == 'rejected',
                          onTap: () =>
                              setState(() => _statusFilter = 'rejected'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildRequestList(
                    query: query,
                    items: data.leaves,
                    kind: 'leaves',
                    isCompanyAdmin: isCompanyAdmin,
                    showActions: _statusFilter.isEmpty,
                    s: s,
                    titleBuilder: (item) =>
                        '${(item['user'] as Map<String, dynamic>?)?['name'] ?? 'Employee'} • ${item['leave_type'] ?? ''}',
                    subtitleBuilder: (item) =>
                        '${item['start_date']} → ${item['end_date']}\n${item['reason'] ?? ''}',
                  ),
                  _buildRequestList(
                    query: query,
                    items: data.overtime,
                    kind: 'overtime',
                    isCompanyAdmin: isCompanyAdmin,
                    showActions: _statusFilter.isEmpty,
                    s: s,
                    titleBuilder: (item) =>
                        '${(item['user'] as Map<String, dynamic>?)?['name'] ?? 'Employee'} • ${item['hours']}h OT',
                    subtitleBuilder: (item) =>
                        '${item['date']} (${_fmtTime(item['start_time'])}–${_fmtTime(item['end_time'])})\n${item['reason'] ?? ''}',
                  ),
                  _buildRequestList(
                    query: query,
                    items: data.adjustments,
                    kind: 'adjustments',
                    isCompanyAdmin: isCompanyAdmin,
                    showActions: _statusFilter.isEmpty,
                    s: s,
                    titleBuilder: (item) =>
                        '${(item['user'] as Map<String, dynamic>?)?['name'] ?? 'Employee'} • ${item['date']}',
                    subtitleBuilder: (item) =>
                        '${s.checkInTimeLabel}: ${_fmtTime(item['requested_check_in'])} • ${s.checkOutTimeLabel}: ${_fmtTime(item['requested_check_out'])}\n${item['reason'] ?? ''}',
                  ),
                  Column(
                    children: [
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () => setState(
                                () => _teamDate = _teamDate.subtract(
                                  const Duration(days: 1),
                                ),
                              ),
                              icon: const Icon(Icons.chevron_left_rounded),
                            ),
                            TextButton.icon(
                              onPressed: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _teamDate,
                                  firstDate: DateTime.now().subtract(
                                    const Duration(days: 90),
                                  ),
                                  lastDate: DateTime.now(),
                                );
                                if (picked != null) {
                                  setState(() => _teamDate = picked);
                                }
                              },
                              icon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 16,
                                color: AppColors.emerald,
                              ),
                              label: Text(
                                DateFormat('yyyy-MM-dd').format(_teamDate),
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => setState(
                                () => _teamDate = _teamDate.add(
                                  const Duration(days: 1),
                                ),
                              ),
                              icon: const Icon(Icons.chevron_right_rounded),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: RefreshIndicator(
                          onRefresh: () => ref.refresh(
                            _managerDashboardProvider(query).future,
                          ),
                          child: data.attendance.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    const SizedBox(height: 80),
                                    Center(
                                      child: Text(
                                        s.noTeamCheckInsToday,
                                        style: const TextStyle(
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.separated(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.all(16),
                                  itemCount: data.attendance.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (_, idx) {
                                    final row = data.attendance[idx];
                                    final emp =
                                        row['user'] as Map<String, dynamic>? ??
                                        const {};
                                    final branch =
                                        row['branch'] as Map<String, dynamic>?;
                                    return Card(
                                      elevation: 0,
                                      color: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        side: const BorderSide(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      child: ListTile(
                                        title: Text(
                                          (emp['name'] as String?) ??
                                              'Employee',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        subtitle: Text(
                                          '${branch?['name'] ?? '—'} · ${s.checkInTimeLabel} ${_fmtTime(row['check_in_time'])} · ${s.checkOutTimeLabel} ${_fmtTime(row['check_out_time'])}',
                                        ),
                                        trailing: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: row['status'] == 'late'
                                                ? AppColors.amberLight
                                                : AppColors.emeraldLight,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            s.statusLabel(
                                              (row['status'] as String?) ??
                                                  'present',
                                            ),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: row['status'] == 'late'
                                                  ? AppColors.amberDark
                                                  : AppColors.emeraldDeep,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestList({
    required _ManagerQuery query,
    required List<Map<String, dynamic>> items,
    required String kind,
    required bool isCompanyAdmin,
    required bool showActions,
    required AppStrings s,
    required String Function(Map<String, dynamic>) titleBuilder,
    required String Function(Map<String, dynamic>) subtitleBuilder,
  }) {
    return RefreshIndicator(
      onRefresh: () => ref.refresh(_managerDashboardProvider(query).future),
      child: items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 80),
                Center(
                  child: Text(
                    s.noPendingApprovals,
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final item = items[idx];
                final uuid = (item['uuid'] as String?) ?? '';
                final busy = _busyUuid == uuid;
                final status = (item['status'] as String?) ?? 'pending';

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
                                titleBuilder(item),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            if (!showActions) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: status == 'approved'
                                      ? AppColors.emeraldLight
                                      : AppColors.dangerLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  s.statusLabel(status),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: status == 'approved'
                                        ? AppColors.emeraldDeep
                                        : AppColors.dangerDark,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subtitleBuilder(item),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                        if (showActions) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              OutlinedButton(
                                onPressed: busy
                                    ? null
                                    : () => _decide(
                                        kind: kind,
                                        uuid: uuid,
                                        approve: false,
                                        isCompanyAdmin: isCompanyAdmin,
                                        s: s,
                                      ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.danger,
                                  side: const BorderSide(
                                    color: AppColors.dangerBorder,
                                  ),
                                ),
                                child: Text(s.rejectBtn),
                              ),
                              FilledButton(
                                onPressed: busy
                                    ? null
                                    : () => _decide(
                                        kind: kind,
                                        uuid: uuid,
                                        approve: true,
                                        isCompanyAdmin: isCompanyAdmin,
                                        s: s,
                                      ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.emerald,
                                ),
                                child: busy
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        isCompanyAdmin
                                            ? s.approveFinalBtn
                                            : s.approveToHrBtn,
                                      ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: active,
      selectedColor: AppColors.emeraldLight,
      backgroundColor: AppColors.canvas,
      side: BorderSide(
        color: active ? AppColors.emerald : AppColors.border,
      ),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        color: active ? AppColors.emeraldDeep : AppColors.textSecondary,
      ),
      onSelected: (_) => onTap(),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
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
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
