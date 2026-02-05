import 'package:cloud_firestore/cloud_firestore.dart';

class EmployeeModel {
  final String id;
  final String name;
  final double salary;
  final Timestamp createdAt;

  EmployeeModel({
    required this.id,
    required this.name,
    required this.salary,
    required this.createdAt,
  });

  EmployeeModel copyWith({
    String? id,
    String? name,
    double? salary,
    Timestamp? createdAt,
  }) {
    return EmployeeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      salary: salary ?? this.salary,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      salary: (json['salary'] ?? 0).toDouble(),
      createdAt: (json['createdAt'] as Timestamp?) ?? Timestamp.now(),
    );
  }
}
