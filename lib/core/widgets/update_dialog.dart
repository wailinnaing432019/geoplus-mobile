import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_strings.dart';
import '../network/api_exception.dart';
import '../providers/locale_provider.dart';
import '../services/app_update_service.dart';

class UpdateDialog extends ConsumerStatefulWidget {
  const UpdateDialog({
    super.key,
    required this.updateInfo,
  });

  final AppUpdateInfo updateInfo;

  @override
  ConsumerState<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends ConsumerState<UpdateDialog> {
  bool _isDownloading = false;
  bool _isOpeningInstaller = false;
  double? _progress;
  int _receivedBytes = 0;
  int _totalBytes = 0;
  String? _errorMessage;
  CancelToken? _cancelToken;

  @override
  void dispose() {
    _cancelToken?.cancel('Dialog disposed');
    super.dispose();
  }

  Future<void> _startUpdate() async {
    final token = CancelToken();
    setState(() {
      _cancelToken = token;
      _isDownloading = true;
      _isOpeningInstaller = false;
      _progress = null;
      _receivedBytes = 0;
      _totalBytes = 0;
      _errorMessage = null;
    });

    try {
      final service = ref.read(appUpdateServiceProvider);
      await service.downloadAndInstallApk(
        url: widget.updateInfo.downloadUrl,
        cancelToken: token,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _receivedBytes = received;
            _totalBytes = total;
            _progress = total > 0 ? (received / total).clamp(0.0, 1.0) : null;
            if (total > 0 && received >= total) {
              _isOpeningInstaller = true;
            }
          });
        },
      );

      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _isOpeningInstaller = false;
      });
    } catch (err) {
      if (!mounted) return;
      if (err is DioException && CancelToken.isCancel(err)) {
        return;
      }
      final s = AppStrings.of(ref.read(localeProvider));
      final friendly = err is DioException
          ? ApiException.fromDioException(err).message
          : s.unexpectedErrorMsg;
      setState(() {
        _isDownloading = false;
        _isOpeningInstaller = false;
        _errorMessage = friendly;
      });
    }
  }

  String _formatBytes(int bytes) {
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);
    final info = widget.updateInfo;
    final canDismiss = !info.isRequired && !_isDownloading;

    return PopScope(
      canPop: canDismiss,
      child: AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
        contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
        actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: info.isRequired
                    ? const Color(0xFFFEF3C7)
                    : const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                info.isRequired
                    ? Icons.system_update_rounded
                    : Icons.new_releases_rounded,
                color: info.isRequired
                    ? const Color(0xFFD97706)
                    : const Color(0xFF059669),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                info.isRequired
                    ? s.updateRequiredTitle
                    : s.updateAvailableTitle,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _VersionBadge(
                    label: 'v${info.installedVersion}',
                    bgColor: const Color(0xFFF1F5F9),
                    textColor: const Color(0xFF475569),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  _VersionBadge(
                    label: 'v${info.latestVersion}',
                    bgColor: const Color(0xFFECFDF5),
                    textColor: const Color(0xFF047857),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                info.isRequired ? s.updateMandatoryDesc : s.updateOptionalDesc,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF475569),
                  height: 1.45,
                ),
              ),
              if (info.releaseNotes != null &&
                  info.releaseNotes!.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.updateWhatsNew,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF059669),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        info.releaseNotes!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF334155),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_isDownloading) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _isOpeningInstaller
                            ? s.updateOpeningInstaller
                            : s.updateDownloading,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    if (_progress != null)
                      Text(
                        '${(_progress! * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF059669),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE2E8F0),
                    color: const Color(0xFF059669),
                  ),
                ),
                if (_totalBytes > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${_formatBytes(_receivedBytes)} / ${_formatBytes(_totalBytes)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ],
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFB91C1C),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          if (!info.isRequired && !_isDownloading)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF64748B),
              ),
              child: Text(s.updateLater),
            ),
          FilledButton.icon(
            onPressed: _isDownloading ? null : _startUpdate,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF059669),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: _isDownloading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.download_rounded, size: 18),
            label: Text(
              _errorMessage != null ? s.updateRetry : s.updateNow,
            ),
          ),
        ],
      ),
    );
  }
}

class _VersionBadge extends StatelessWidget {
  const _VersionBadge({
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  final String label;
  final Color bgColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}
