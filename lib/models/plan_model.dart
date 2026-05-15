import 'package:cloud_firestore/cloud_firestore.dart';

class PlanModel {
  final String id;
  final String createdByName;
  final String title;
  final String description;
  final double targetAmount;
  final DateTime targetDate;
  final String status; // pending, in-progress, completed

  PlanModel({
    required this.id,
    required this.createdByName,
    required this.title,
    required this.description,
    required this.targetAmount,
    required this.targetDate,
    this.status = 'pending',
  });

  Map<String, dynamic> toMap() => {
        'createdByName': createdByName,
        'title': title,
        'description': description,
        'targetAmount': targetAmount,
        'targetDate': Timestamp.fromDate(targetDate),
        'status': status,
      };

  factory PlanModel.fromMap(Map<String, dynamic> map, String id) => PlanModel(
        id: id,
        createdByName: map['createdByName'] ?? '',
        title: map['title'] ?? '',
        description: map['description'] ?? '',
        targetAmount: (map['targetAmount'] as num).toDouble(),
        targetDate: (map['targetDate'] as Timestamp).toDate(),
        status: map['status'] ?? 'pending',
      );
}
