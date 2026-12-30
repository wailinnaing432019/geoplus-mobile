import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';

class NrcTownshipItem {
  const NrcTownshipItem({
    required this.id,
    required this.regionCode,
    required this.townshipEn,
    required this.townshipMm,
  });

  final int id;
  final int regionCode;
  final String townshipEn;
  final String townshipMm;

  factory NrcTownshipItem.fromJson(Map<String, dynamic> json) {
    return NrcTownshipItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      regionCode: (json['region_code'] as num?)?.toInt() ?? 12,
      townshipEn: (json['township_en'] as String?) ?? '',
      townshipMm: (json['township_mm'] as String?) ?? '',
    );
  }
}

final nrcTownshipsProvider =
    FutureProvider.family<List<NrcTownshipItem>, int>((ref, regionCode) async {
  final dio = ref.watch(dioClientProvider);
  final res = await dio.get(
    ApiEndpoints.nrcTownships,
    queryParameters: {'region_code': regionCode},
  );
  final raw = res.data['data'];
  if (raw is List) {
    return raw
        .whereType<Map<String, dynamic>>()
        .map(NrcTownshipItem.fromJson)
        .toList();
  }
  return const [];
});

class MyanmarNrcPicker extends ConsumerStatefulWidget {
  const MyanmarNrcPicker({
    super.key,
    required this.initialValue,
    required this.onChanged,
    this.requiredField = false,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;
  final bool requiredField;

  @override
  ConsumerState<MyanmarNrcPicker> createState() => _MyanmarNrcPickerState();
}

class _MyanmarNrcPickerState extends ConsumerState<MyanmarNrcPicker> {
  static const _mmDigits = ['၀', '၁', '၂', '၃', '၄', '၅', '၆', '၇', '၈', '၉'];
  static const _citizenTypes = [
    ('N', '(N) / (နိုင်)', 'နိုင်'),
    ('E', '(E) / (ဧည့်)', 'ဧည့်'),
    ('P', '(P) / (ပြု)', 'ပြု'),
    ('T', '(T) / (သာ)', 'သာ'),
  ];

  late int _region;
  late String _township;
  late String _citizen;
  late TextEditingController _digitsCtrl;
  late TextEditingController _manualTownshipCtrl;
  bool _manualMode = false;

  @override
  void initState() {
    super.initState();
    final match = RegExp(r'^(\d{1,2})/([A-Za-z]+)\(([A-Za-z]+)\)(\d{0,6})$')
        .firstMatch(widget.initialValue.trim());
    _region = match != null
        ? (int.tryParse(match.group(1) ?? '12') ?? 12).clamp(1, 14)
        : 12;
    _township = match?.group(2) ?? '';
    _citizen = (match?.group(3) ?? 'N').toUpperCase();
    _digitsCtrl = TextEditingController(text: match?.group(4) ?? '');
    _manualTownshipCtrl = TextEditingController(text: _township);
  }

  @override
  void dispose() {
    _digitsCtrl.dispose();
    _manualTownshipCtrl.dispose();
    super.dispose();
  }

  String _toMmDigits(String s) {
    final buf = StringBuffer();
    for (final ch in s.split('')) {
      final idx = int.tryParse(ch);
      buf.write(idx != null && idx >= 0 && idx <= 9 ? _mmDigits[idx] : ch);
    }
    return buf.toString();
  }

  void _emit() {
    final cleanTownship = _township.replaceAll(RegExp(r'[^A-Za-z]'), '');
    final cleanDigits = _digitsCtrl.text.replaceAll(RegExp(r'\D'), '');
    if (cleanTownship.isEmpty && cleanDigits.isEmpty) {
      widget.onChanged('');
      return;
    }
    widget.onChanged('$_region/$cleanTownship($_citizen)$cleanDigits');
  }

  Future<void> _pickTownship(List<NrcTownshipItem> items) async {
    String query = '';
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filtered = items
                .where((t) =>
                    query.isEmpty ||
                    t.townshipEn.toLowerCase().contains(query.toLowerCase()) ||
                    t.townshipMm.contains(query))
                .toList();
            return DraggableScrollableSheet(
              initialChildSize: 0.65,
              maxChildSize: 0.9,
              expand: false,
              builder: (_, ctrl) => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search MaLaNa or မလန...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (v) => setModalState(() => query = v),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      controller: ctrl,
                      itemCount: filtered.length + 1,
                      itemBuilder: (_, idx) {
                        if (idx == filtered.length) {
                          return ListTile(
                            leading: const Icon(Icons.edit_outlined),
                            title: const Text('Other (Manual Entry)'),
                            onTap: () => Navigator.of(ctx).pop('__OTHER__'),
                          );
                        }
                        final item = filtered[idx];
                        return ListTile(
                          title: Text('${item.townshipEn} (${item.townshipMm})'),
                          onTap: () => Navigator.of(ctx).pop(item.townshipEn),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (picked == null) return;
    setState(() {
      if (picked == '__OTHER__') {
        _manualMode = true;
        _township = _manualTownshipCtrl.text;
      } else {
        _manualMode = false;
        _township = picked;
        _manualTownshipCtrl.text = picked;
      }
    });
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final townshipsAsync = ref.watch(nrcTownshipsProvider(_region));
    final townships = townshipsAsync.asData?.value ?? const <NrcTownshipItem>[];
    final matched = townships.cast<NrcTownshipItem?>().firstWhere(
          (t) => t?.townshipEn == _township,
          orElse: () => null,
        );
    final citizenMm = _citizenTypes
        .firstWhere((c) => c.$1 == _citizen, orElse: () => _citizenTypes.first)
        .$3;
    final enPreview =
        _township.isNotEmpty ? '$_region/$_township($_citizen)${_digitsCtrl.text}' : '';
    final mmPreview = _township.isNotEmpty
        ? '${_toMmDigits('$_region')}/${matched?.townshipMm ?? _township}($citizenMm)${_toMmDigits(_digitsCtrl.text)}'
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'NRC Number${widget.requiredField ? ' *' : ''}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textHeading,
              ),
            ),
            if (enPreview.isNotEmpty)
              Flexible(
                child: Text(
                  '$enPreview · $mmPreview',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.emerald,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<int>(
                initialValue: _region,
                decoration: const InputDecoration(
                  labelText: 'State',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: List.generate(
                  14,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text('${i + 1} (${_toMmDigits('${i + 1}')})'),
                  ),
                ),
                onChanged: (val) {
                  if (val == null) return;
                  setState(() {
                    _region = val;
                    _township = '';
                    _manualTownshipCtrl.clear();
                  });
                  _emit();
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: _manualMode
                  ? TextFormField(
                      controller: _manualTownshipCtrl,
                      decoration: InputDecoration(
                        labelText: 'Township',
                        border: const OutlineInputBorder(),
                        isDense: true,
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.list_rounded, size: 18),
                          onPressed: () => setState(() => _manualMode = false),
                        ),
                      ),
                      onChanged: (v) {
                        setState(() => _township = v);
                        _emit();
                      },
                    )
                  : InkWell(
                      onTap: () => _pickTownship(townships),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Township',
                          border: OutlineInputBorder(),
                          isDense: true,
                          suffixIcon: Icon(Icons.arrow_drop_down),
                        ),
                        child: Text(
                          _township.isNotEmpty
                              ? (matched != null
                                  ? '${matched.townshipEn} (${matched.townshipMm})'
                                  : _township)
                              : (townshipsAsync.isLoading ? 'Loading...' : 'Select'),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: DropdownButtonFormField<String>(
                initialValue: _citizen,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: _citizenTypes
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.$1,
                        child: Text(c.$2, style: const TextStyle(fontSize: 12.5)),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val == null) return;
                  setState(() => _citizen = val);
                  _emit();
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: _digitsCtrl,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: '6-Digit Number',
                  counterText: '',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (_) {
                  setState(() {});
                  _emit();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
