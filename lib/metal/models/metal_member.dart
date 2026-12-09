// SPDX-FileCopyrightText: 2025-Present METAL Men LLC
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:hive_flutter/hive_flutter.dart';

@HiveType(typeId: 0)
class MetalMember extends HiveObject {
  @HiveField(0)
  final String email;
  @HiveField(1)
  final String phone;
  @HiveField(2)
  final String shortBio;
  @HiveField(3)
  final String interest;
  @HiveField(4)
  final String linkedin;
  @HiveField(5)
  final String city;
  @HiveField(6)
  final String state;
  @HiveField(7)
  final String country;
  @HiveField(8)
  final List<String> roles;

  MetalMember({
    required this.email,
    this.phone = '',
    this.shortBio = '',
    this.interest = '',
    this.linkedin = '',
    this.city = '',
    this.state = '',
    this.country = '',
    this.roles = const [],
  });

  factory MetalMember.fromJson(Map<String, dynamic> json) {
    return MetalMember(
      email: json['email'],
      phone: json['phone'] ?? '',
      shortBio: json['shortBio'] ?? '',
      interest: json['interest'] ?? '',
      linkedin: json['linkedin'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      country: json['country'] ?? '',
      roles: List<String>.from(json['roles']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'phone': phone,
      'shortBio': shortBio,
      'interest': interest,
      'linkedin': linkedin,
      'city': city,
      'state': state,
      'country': country,
      'roles': roles,
    };
  }
}

class MetalMemberAdapter extends TypeAdapter<MetalMember> {
  @override
  final int typeId = 0;

  @override
  MetalMember read(BinaryReader reader) {
    return MetalMember(
      email: reader.read(),
      phone: reader.read(),
      shortBio: reader.read(),
      interest: reader.read(),
      linkedin: reader.read(),
      city: reader.read(),
      state: reader.read(),
      country: reader.read(),
      roles: reader.read(),
    );
  }

  @override
  void write(BinaryWriter writer, MetalMember obj) {
    writer.write(obj.email);
    writer.write(obj.phone);
    writer.write(obj.shortBio);
    writer.write(obj.interest);
    writer.write(obj.linkedin);
    writer.write(obj.city);
    writer.write(obj.state);
    writer.write(obj.country);
    writer.write(obj.roles);
  }
}
