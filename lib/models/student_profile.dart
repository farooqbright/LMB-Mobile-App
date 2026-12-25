class StudentProfile {
  const StudentProfile({
    required this.id,
    this.fullName,
    this.rollNumber,
    this.photoUrl,
    this.gender,
    this.dateOfBirth,
    this.religion,
    this.bForm,
    this.city,
    this.residentialAddress,
    this.statusLabel,
    this.branchName,
    this.className,
    this.sectionName,
    this.sessionName,
    this.fatherName,
    this.fatherPhone,
    this.fatherCnic,
    this.motherName,
    this.motherPhone,
  });

  final int id;
  final String? fullName;
  final String? rollNumber;
  final String? photoUrl;
  final String? gender;
  final String? dateOfBirth;
  final String? religion;
  final String? bForm;
  final String? city;
  final String? residentialAddress;
  final String? statusLabel;
  final String? branchName;
  final String? className;
  final String? sectionName;
  final String? sessionName;
  final String? fatherName;
  final String? fatherPhone;
  final String? fatherCnic;
  final String? motherName;
  final String? motherPhone;

  String get displayName {
    final name = fullName?.trim() ?? '';
    return name.isEmpty ? 'Student' : name;
  }

  String get classLabel {
    final klass = className?.trim() ?? '';
    final section = sectionName?.trim() ?? '';
    if (klass.isNotEmpty && section.isNotEmpty) return '$klass — $section';
    if (klass.isNotEmpty) return klass;
    return section;
  }

  String get initials {
    final parts = displayName.split(RegExp(r'\s+')).where((part) => part.isNotEmpty);
    if (parts.isEmpty) return 'S';
    final first = parts.first;
    final last = parts.length > 1 ? parts.last : '';
    return ((first.isNotEmpty ? first[0] : '') + (last.isNotEmpty ? last[0] : ''))
        .toUpperCase();
  }

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      id: _asInt(json['id']) ?? 0,
      fullName: _asString(json['full_name']),
      rollNumber: _asString(json['roll_number']),
      photoUrl: _asString(json['photo_url']),
      gender: _asString(json['gender']),
      dateOfBirth: _asString(json['date_of_birth']),
      religion: _asString(json['religion']),
      bForm: _asString(json['b_form']),
      city: _asString(json['city']),
      residentialAddress: _asString(json['residential_address']),
      statusLabel: _asString(json['status_label']),
      branchName: _asString(json['branch_name']),
      className: _asString(json['class_name']),
      sectionName: _asString(json['section_name']),
      sessionName: _asString(json['session_name']),
      fatherName: _asString(json['father_name']),
      fatherPhone: _asString(json['father_phone']),
      fatherCnic: _asString(json['father_cnic']),
      motherName: _asString(json['mother_name']),
      motherPhone: _asString(json['mother_phone']),
    );
  }
}

String? _asString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
