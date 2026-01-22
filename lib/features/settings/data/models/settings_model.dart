import 'package:equatable/equatable.dart';

class Settings extends Equatable {
  final String companyName;
  final String companyAddress;
  final String phoneNumber;
  final String logoPath;

  const Settings({
    required this.companyName,
    required this.companyAddress,
    required this.phoneNumber,
    required this.logoPath,
  });

  factory Settings.fromMap(Map<String, dynamic> map) {
    return Settings(
      companyName: map['company_name'] ?? '',
      companyAddress: map['company_address'] ?? '',
      phoneNumber: map['phone_number'] ?? '',
      logoPath: map['logo_path'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'company_name': companyName,
      'company_address': companyAddress,
      'phone_number': phoneNumber,
      'logo_path': logoPath,
    };
  }

  Settings copyWith({
    String? companyName,
    String? companyAddress,
    String? phoneNumber,
    String? logoPath,
  }) {
    return Settings(
      companyName: companyName ?? this.companyName,
      companyAddress: companyAddress ?? this.companyAddress,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      logoPath: logoPath ?? this.logoPath,
    );
  }

  @override
  List<Object?> get props => [
    companyName,
    companyAddress,
    phoneNumber,
    logoPath,
  ];
}
