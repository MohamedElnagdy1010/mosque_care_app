import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/khadem_theme.dart';

import '../../domain/entities/new_mosque_draft.dart';
import '../pages/mosque_location_picker_screen.dart';

class NewMosqueForm extends StatefulWidget {
  const NewMosqueForm({super.key, this.initialDraft, required this.onSave});

  final NewMosqueDraft? initialDraft;
  final ValueChanged<NewMosqueDraft> onSave;

  @override
  State<NewMosqueForm> createState() => _NewMosqueFormState();
}

class _NewMosqueFormState extends State<NewMosqueForm> {
  static const _brown = KhademColors.darkBrown;

  late final TextEditingController _nameController;
  late final TextEditingController _districtController;
  late final TextEditingController _imamNameController;
  late final TextEditingController _imamPhoneController;
  late final TextEditingController _muezzinNameController;
  late final TextEditingController _muezzinPhoneController;

  String? _type;
  LatLng? _location;

  @override
  void initState() {
    super.initState();

    final draft = widget.initialDraft;

    _nameController = TextEditingController(text: draft?.name ?? '');

    _districtController = TextEditingController(text: draft?.district ?? '');

    _imamNameController = TextEditingController(text: draft?.imamName ?? '');

    _imamPhoneController = TextEditingController(text: draft?.imamPhone ?? '');

    _muezzinNameController = TextEditingController(
      text: draft?.muezzinName ?? '',
    );

    _muezzinPhoneController = TextEditingController(
      text: draft?.muezzinPhone ?? '',
    );

    _type = draft?.type;

    if (draft != null && draft.hasCoordinates) {
      _location = LatLng(draft.latitude!, draft.longitude!);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _districtController.dispose();
    _imamNameController.dispose();
    _imamPhoneController.dispose();
    _muezzinNameController.dispose();
    _muezzinPhoneController.dispose();

    super.dispose();
  }

  Future<void> _pickLocation() async {
    FocusScope.of(context).unfocus();

    final location = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute<LatLng>(
        builder: (_) => MosqueLocationPickerScreen(initialLocation: _location),
      ),
    );

    if (!mounted || location == null) return;

    setState(() {
      _location = location;
    });
  }

  void _save() {
    final draft = NewMosqueDraft(
      name: _nameController.text.trim(),
      type: _type ?? '',
      district: _districtController.text.trim(),
      latitude: _location?.latitude,
      longitude: _location?.longitude,
      imamName: _imamNameController.text.trim(),
      imamPhone: _imamPhoneController.text.trim(),
      muezzinName: _muezzinNameController.text.trim(),
      muezzinPhone: _muezzinPhoneController.text.trim(),
    );

    final error = draft.validate();

    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));

      return;
    }

    FocusScope.of(context).unfocus();

    widget.onSave(draft);
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        textDirection: keyboardType == TextInputType.phone
            ? TextDirection.ltr
            : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          color: _brown,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = _location;

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(16),
      children: [
        _sectionTitle('البيانات الأساسية'),

        _field(
          controller: _nameController,
          label: 'اسم المسجد *',
          icon: Icons.mosque_outlined,
        ),

        DropdownButtonFormField<String>(
          initialValue: _type,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'نوع المسجد *',
            prefixIcon: const Icon(Icons.category_outlined),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: NewMosqueDraft.allowedTypes.map((type) {
            return DropdownMenuItem(value: type, child: Text(type));
          }).toList(),
          onChanged: (value) {
            setState(() {
              _type = value;
            });
          },
        ),

        const SizedBox(height: 14),

        _field(
          controller: _districtController,
          label: 'اسم الحي *',
          icon: Icons.location_city_outlined,
        ),

        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(Icons.location_on_outlined, color: _brown),
            title: Text(
              location == null ? 'تحديد موقع المسجد' : 'تم تحديد موقع المسجد',
            ),
            subtitle: Text(
              location == null
                  ? 'اختياري — اختر الموقع من الخريطة'
                  : '${location.latitude.toStringAsFixed(6)}, '
                        '${location.longitude.toStringAsFixed(6)}',
            ),
            trailing: location == null
                ? const Icon(Icons.chevron_left)
                : IconButton(
                    tooltip: 'إزالة الموقع',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _location = null;
                      });
                    },
                  ),
            onTap: _pickLocation,
          ),
        ),

        const SizedBox(height: 24),

        _sectionTitle('بيانات الإمام والمؤذن'),

        const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: Text('جميع البيانات التالية اختيارية.'),
        ),

        _field(
          controller: _imamNameController,
          label: 'اسم الإمام',
          icon: Icons.person_outline,
        ),

        _field(
          controller: _imamPhoneController,
          label: 'رقم جوال الإمام',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
        ),

        _field(
          controller: _muezzinNameController,
          label: 'اسم المؤذن',
          icon: Icons.person_outline,
        ),

        _field(
          controller: _muezzinPhoneController,
          label: 'رقم جوال المؤذن',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
        ),

        const SizedBox(height: 8),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF1E4CC),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: _brown),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'سيتم إرسال بيانات المسجد مع طلب الخدمة، '
                  'ويخضع المسجد الجديد لمراجعة الإدارة واعتمادها.',
                  style: TextStyle(color: _brown),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('حفظ البيانات ومتابعة الطلب'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _brown,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }
}
