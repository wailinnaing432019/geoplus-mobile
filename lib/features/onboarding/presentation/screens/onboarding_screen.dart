import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../widgets/myanmar_nrc_picker.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  bool _loading = true;
  bool _submitting = false;
  String? _error;

  Map<String, String> _fields = {};
  bool _mandatory = false;

  String _nrcNumber = '';
  String _dob = '';
  String _gender = '';
  final _addressCtrl = TextEditingController();
  final _ecNameCtrl = TextEditingController();
  final _ecRelCtrl = TextEditingController();
  final _ecPhoneCtrl = TextEditingController();
  final _ssbCtrl = TextEditingController();

  File? _nrcFrontFile;
  File? _nrcBackFile;
  String? _existingFrontUrl;
  String? _existingBackUrl;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _ecNameCtrl.dispose();
    _ecRelCtrl.dispose();
    _ecPhoneCtrl.dispose();
    _ssbCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final res = await ref.read(dioClientProvider).get(ApiEndpoints.meOnboarding);
      final data = res.data['data'] as Map<String, dynamic>;
      final profile = (data['profile'] as Map<String, dynamic>?) ?? {};
      final rawFields = (data['onboarding_fields'] as Map<String, dynamic>?) ?? {};
      setState(() {
        _fields = rawFields.map((k, v) => MapEntry(k, v.toString()));
        _mandatory = (data['onboarding_mandatory_before_checkin'] as bool?) ?? false;
        _nrcNumber = (profile['nrc_number'] as String?) ?? '';
        _dob = (profile['date_of_birth'] as String?) ?? '';
        _gender = (profile['gender'] as String?) ?? '';
        _addressCtrl.text = (profile['address'] as String?) ?? '';
        _ecNameCtrl.text = (profile['emergency_contact_name'] as String?) ?? '';
        _ecRelCtrl.text = (profile['emergency_contact_relation'] as String?) ?? '';
        _ecPhoneCtrl.text = (profile['emergency_contact_phone'] as String?) ?? '';
        _ssbCtrl.text = (profile['ssb_number'] as String?) ?? '';
        _existingFrontUrl = data['nrc_front_url'] as String?;
        _existingBackUrl = data['nrc_back_url'] as String?;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load onboarding profile.';
        _loading = false;
      });
    }
  }

  Future<void> _pickPhoto(bool isFront) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take Photo'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 1600,
    );
    if (picked == null) return;

    setState(() {
      if (isFront) {
        _nrcFrontFile = File(picked.path);
      } else {
        _nrcBackFile = File(picked.path);
      }
    });
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    if ((_fields['nrc_number'] ?? 'optional') == 'required' && _nrcNumber.trim().isEmpty) {
      setState(() => _error = 'NRC Number is required.');
      return;
    }
    if ((_fields['nrc_photos'] ?? 'optional') == 'required') {
      if (_nrcFrontFile == null && (_existingFrontUrl == null || _existingFrontUrl!.isEmpty)) {
        setState(() => _error = 'NRC Front photo is required.');
        return;
      }
      if (_nrcBackFile == null && (_existingBackUrl == null || _existingBackUrl!.isEmpty)) {
        setState(() => _error = 'NRC Back photo is required.');
        return;
      }
    }
    if ((_fields['date_of_birth'] ?? 'optional') == 'required' && _dob.isEmpty) {
      setState(() => _error = 'Date of Birth is required.');
      return;
    }

    setState(() => _submitting = true);
    try {
      final map = <String, dynamic>{};
      if ((_fields['nrc_number'] ?? 'optional') != 'hidden' && _nrcNumber.trim().isNotEmpty) {
        map['nrc_number'] = _nrcNumber.trim();
      }
      if ((_fields['date_of_birth'] ?? 'optional') != 'hidden' && _dob.isNotEmpty) {
        map['date_of_birth'] = _dob;
      }
      if ((_fields['gender'] ?? 'optional') != 'hidden' && _gender.isNotEmpty) {
        map['gender'] = _gender;
      }
      if ((_fields['address'] ?? 'optional') != 'hidden' && _addressCtrl.text.trim().isNotEmpty) {
        map['address'] = _addressCtrl.text.trim();
      }
      if ((_fields['emergency_contact'] ?? 'optional') != 'hidden') {
        if (_ecNameCtrl.text.trim().isNotEmpty) {
          map['emergency_contact_name'] = _ecNameCtrl.text.trim();
        }
        if (_ecRelCtrl.text.trim().isNotEmpty) {
          map['emergency_contact_relation'] = _ecRelCtrl.text.trim();
        }
        if (_ecPhoneCtrl.text.trim().isNotEmpty) {
          map['emergency_contact_phone'] = _ecPhoneCtrl.text.trim();
        }
      }
      if ((_fields['ssb_number'] ?? 'hidden') != 'hidden' && _ssbCtrl.text.trim().isNotEmpty) {
        map['ssb_number'] = _ssbCtrl.text.trim();
      }
      if (_nrcFrontFile != null) {
        map['nrc_front'] = await MultipartFile.fromFile(_nrcFrontFile!.path);
      }
      if (_nrcBackFile != null) {
        map['nrc_back'] = await MultipartFile.fromFile(_nrcBackFile!.path);
      }

      await ref.read(dioClientProvider).post(
            ApiEndpoints.meOnboarding,
            data: FormData.fromMap(map),
          );
      await ref.read(authProvider.notifier).refreshProfile();
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on DioException catch (e) {
      final data = e.response?.data;
      setState(() {
        _error = data is Map
            ? (data['message']?.toString() ?? 'Failed to save profile.')
            : 'Failed to save profile.';
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Text(
                      _mandatory
                          ? 'HR requires completing your profile before your first check-in.'
                          : 'Fill in your NRC & personal details for HR records.',
                      style: const TextStyle(fontSize: 12.5, color: Color(0xFF065F46)),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(fontSize: 12.5, color: Color(0xFF991B1B)),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if ((_fields['nrc_number'] ?? 'optional') != 'hidden') ...[
                    MyanmarNrcPicker(
                      initialValue: _nrcNumber,
                      requiredField: (_fields['nrc_number'] ?? 'optional') == 'required',
                      onChanged: (v) => _nrcNumber = v,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if ((_fields['nrc_photos'] ?? 'optional') != 'hidden') ...[
                    Text(
                      'NRC Photos${(_fields['nrc_photos'] ?? 'optional') == 'required' ? ' *' : ''}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textHeading,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _NrcPhotoCard(
                            label: 'NRC Front',
                            file: _nrcFrontFile,
                            networkUrl: _existingFrontUrl,
                            onTap: () => _pickPhoto(true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _NrcPhotoCard(
                            label: 'NRC Back',
                            file: _nrcBackFile,
                            networkUrl: _existingBackUrl,
                            onTap: () => _pickPhoto(false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  if ((_fields['date_of_birth'] ?? 'optional') != 'hidden') ...[
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.tryParse(_dob) ?? DateTime(1995, 1, 1),
                          firstDate: DateTime(1940),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() {
                            _dob =
                                '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText:
                              'Date of Birth${(_fields['date_of_birth'] ?? 'optional') == 'required' ? ' *' : ''}',
                          border: const OutlineInputBorder(),
                          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                        ),
                        child: Text(_dob.isNotEmpty ? _dob : 'Select date'),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if ((_fields['gender'] ?? 'optional') != 'hidden') ...[
                    DropdownButtonFormField<String>(
                      initialValue: _gender.isNotEmpty ? _gender : null,
                      decoration: InputDecoration(
                        labelText:
                            'Gender${(_fields['gender'] ?? 'optional') == 'required' ? ' *' : ''}',
                        border: const OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'male', child: Text('Male')),
                        DropdownMenuItem(value: 'female', child: Text('Female')),
                        DropdownMenuItem(value: 'other', child: Text('Other')),
                      ],
                      onChanged: (v) => setState(() => _gender = v ?? ''),
                      validator: (v) =>
                          (_fields['gender'] ?? 'optional') == 'required' &&
                                  (v == null || v.isEmpty)
                              ? 'Gender is required'
                              : null,
                    ),
                    const SizedBox(height: 14),
                  ],
                  if ((_fields['address'] ?? 'optional') != 'hidden') ...[
                    TextFormField(
                      controller: _addressCtrl,
                      maxLines: 2,
                      maxLength: 500,
                      decoration: InputDecoration(
                        labelText:
                            'Home Address${(_fields['address'] ?? 'optional') == 'required' ? ' *' : ''}',
                        border: const OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          (_fields['address'] ?? 'optional') == 'required' &&
                                  (v == null || v.trim().isEmpty)
                              ? 'Address is required'
                              : null,
                    ),
                    const SizedBox(height: 14),
                  ],
                  if ((_fields['emergency_contact'] ?? 'optional') != 'hidden') ...[
                    TextFormField(
                      controller: _ecNameCtrl,
                      maxLength: 255,
                      decoration: InputDecoration(
                        labelText:
                            'Emergency Contact Name${(_fields['emergency_contact'] ?? 'optional') == 'required' ? ' *' : ''}',
                        border: const OutlineInputBorder(),
                        counterText: '',
                      ),
                      validator: (v) =>
                          (_fields['emergency_contact'] ?? 'optional') == 'required' &&
                                  (v == null || v.trim().isEmpty)
                              ? 'Emergency contact name is required'
                              : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _ecRelCtrl,
                            maxLength: 100,
                            decoration: const InputDecoration(
                              labelText: 'Relation',
                              border: OutlineInputBorder(),
                              counterText: '',
                            ),
                            validator: (v) =>
                                (_fields['emergency_contact'] ?? 'optional') == 'required' &&
                                        (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _ecPhoneCtrl,
                            keyboardType: TextInputType.phone,
                            maxLength: 50,
                            decoration: const InputDecoration(
                              labelText: 'Phone',
                              border: OutlineInputBorder(),
                              counterText: '',
                            ),
                            validator: (v) =>
                                (_fields['emergency_contact'] ?? 'optional') == 'required' &&
                                        (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],
                  if ((_fields['ssb_number'] ?? 'hidden') != 'hidden') ...[
                    TextFormField(
                      controller: _ssbCtrl,
                      maxLength: 100,
                      decoration: InputDecoration(
                        labelText:
                            'SSB Number${(_fields['ssb_number'] ?? 'hidden') == 'required' ? ' *' : ''}',
                        border: const OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          (_fields['ssb_number'] ?? 'hidden') == 'required' &&
                                  (v == null || v.trim().isEmpty)
                              ? 'SSB Number is required'
                              : null,
                    ),
                    const SizedBox(height: 14),
                  ],
                  const SizedBox(height: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Save & Complete Profile'),
                  ),
                ],
              ),
            ),
    );
  }
}

class _NrcPhotoCard extends StatelessWidget {
  const _NrcPhotoCard({
    required this.label,
    required this.file,
    required this.networkUrl,
    required this.onTap,
  });

  final String label;
  final File? file;
  final String? networkUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 112,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFCBD5E1)),
        ),
        clipBehavior: Clip.antiAlias,
        child: file != null
            ? Image.file(file!, fit: BoxFit.cover, width: double.infinity)
            : (networkUrl != null && networkUrl!.isNotEmpty)
                ? Image.network(networkUrl!, fit: BoxFit.cover, width: double.infinity)
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_a_photo_outlined, color: Color(0xFF64748B)),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
