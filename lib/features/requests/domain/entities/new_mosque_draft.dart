class NewMosqueDraft {
  const NewMosqueDraft({
    required this.name,
    required this.type,
    required this.district,
    this.latitude,
    this.longitude,
    this.imamName = '',
    this.imamPhone = '',
    this.muezzinName = '',
    this.muezzinPhone = '',
  });

  final String name;
  final String type;
  final String district;

  final double? latitude;
  final double? longitude;

  final String imamName;
  final String imamPhone;
  final String muezzinName;
  final String muezzinPhone;

  static const allowedTypes = ['مسجد', 'جامع', 'مصلى عيد'];

  bool get hasCoordinates => latitude != null && longitude != null;

  String? validate() {
    if (name.trim().isEmpty) {
      return 'يرجى إدخال اسم المسجد.';
    }

    if (!allowedTypes.contains(type)) {
      return 'يرجى تحديد نوع المسجد.';
    }

    if (district.trim().isEmpty) {
      return 'يرجى إدخال اسم الحي.';
    }

    if ((latitude == null) != (longitude == null)) {
      return 'يرجى تحديد إحداثيات المسجد كاملة.';
    }

    if (hasCoordinates) {
      final lat = latitude!;
      final lng = longitude!;

      if (!lat.isFinite ||
          !lng.isFinite ||
          lat < -90 ||
          lat > 90 ||
          lng < -180 ||
          lng > 180) {
        return 'إحداثيات المسجد غير صالحة.';
      }
    }

    if (!_isValidOptionalPhone(imamPhone)) {
      return 'يرجى إدخال رقم جوال الإمام بصيغة صحيحة.';
    }

    if (!_isValidOptionalPhone(muezzinPhone)) {
      return 'يرجى إدخال رقم جوال المؤذن بصيغة صحيحة.';
    }

    return null;
  }

  static bool _isValidOptionalPhone(String value) {
    final phone = value.trim();

    if (phone.isEmpty) return true;

    return RegExp(r'^(05\d{8}|\+9665\d{8})$').hasMatch(phone);
  }

  Map<String, dynamic> toApiJson() {
    return {
      'mosque_name': name.trim(),
      'mosque_type': type,
      'mosque_district': district.trim(),
      'mosque_lat': latitude?.toString() ?? '',
      'mosque_lng': longitude?.toString() ?? '',
      'sheikh_name': imamName.trim(),
      'sheikh_phone': imamPhone.trim(),
      'muezzin_name': muezzinName.trim(),
      'muezzin_phone': muezzinPhone.trim(),
    };
  }
}
