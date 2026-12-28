import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/providers/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';

class EmployeeDocumentModel {
  const EmployeeDocumentModel({
    required this.uuid,
    required this.title,
    required this.category,
    required this.fileUrl,
    this.documentNumber,
    this.expiresAt,
    this.notes,
    this.createdAt,
  });

  factory EmployeeDocumentModel.fromJson(Map<String, dynamic> j) {
    return EmployeeDocumentModel(
      uuid: (j['uuid'] as String?) ?? '',
      title: (j['title'] as String?) ?? 'Document',
      category: (j['category'] as String?) ?? 'other',
      fileUrl: (j['file_url'] as String?) ?? '',
      documentNumber: j['document_number'] as String?,
      expiresAt: j['expires_at'] as String?,
      notes: j['notes'] as String?,
      createdAt: j['created_at'] as String?,
    );
  }

  final String uuid;
  final String title;
  final String category;
  final String fileUrl;
  final String? documentNumber;
  final String? expiresAt;
  final String? notes;
  final String? createdAt;
}

final myDocumentsProvider =
    FutureProvider.autoDispose<List<EmployeeDocumentModel>>((ref) async {
      final dio = ref.watch(dioClientProvider);
      final res = await dio.get(ApiEndpoints.myDocuments);
      final list =
          (res.data as Map<String, dynamic>)['data'] as List<dynamic>? ??
          const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(EmployeeDocumentModel.fromJson)
          .toList();
    });

class MyDocumentsScreen extends ConsumerStatefulWidget {
  const MyDocumentsScreen({super.key});

  @override
  ConsumerState<MyDocumentsScreen> createState() => _MyDocumentsScreenState();
}

class _MyDocumentsScreenState extends ConsumerState<MyDocumentsScreen> {
  String? _openingUuid;

  Future<void> _openDocument(EmployeeDocumentModel doc, AppStrings s) async {
    if (doc.fileUrl.isEmpty) return;
    setState(() => _openingUuid = doc.uuid);
    try {
      final tempDir = await getTemporaryDirectory();
      final uri = Uri.tryParse(doc.fileUrl);
      final rawName = uri?.pathSegments.isNotEmpty == true
          ? uri!.pathSegments.last
          : '${doc.uuid}.pdf';
      final savePath = '${tempDir.path}${Platform.pathSeparator}$rawName';

      await Dio().download(doc.fileUrl, savePath);
      final result = await OpenFilex.open(savePath);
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
    final lang = ref.watch(localeProvider);
    final s = AppStrings.of(lang);
    final docsAsync = ref.watch(myDocumentsProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text(s.myDocumentsTitle),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: docsAsync.when(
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
                  onPressed: () => ref.invalidate(myDocumentsProvider),
                  child: Text(s.retryBtn),
                ),
              ],
            ),
          ),
        ),
        data: (docs) {
          if (docs.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => ref.refresh(myDocumentsProvider.future),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 80),
                  const Icon(
                    Icons.folder_open_outlined,
                    size: 42,
                    color: AppColors.textSubtle,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.noDocumentsYet,
                    style: const TextStyle(color: AppColors.textMuted),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.refresh(myDocumentsProvider.future),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: docs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final doc = docs[idx];
                final busy = _openingUuid == doc.uuid;
                return Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.emeraldLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.description_outlined,
                        color: AppColors.emerald,
                      ),
                    ),
                    title: Text(
                      doc.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 3),
                        Text(
                          '${doc.category.toUpperCase()}${doc.documentNumber != null ? ' • ${doc.documentNumber}' : ''}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        if (doc.expiresAt != null)
                          Text(
                            '${s.expiresPrefix} ${doc.expiresAt}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.amber,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        if (doc.notes != null && doc.notes!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              doc.notes!,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    trailing: TextButton(
                      onPressed: busy ? null : () => _openDocument(doc, s),
                      child: busy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              s.openDocumentBtn,
                              style: const TextStyle(
                                color: AppColors.emerald,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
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
