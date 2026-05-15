import 'package:cloud_firestore/cloud_firestore.dart';

class InvestmentModel {
  final String id;
  final String memberId;
  final String memberName;
  final double amount;
  final String type; // cash, property, business, stocks
  final String title;
  final String description;
  final String attachmentUrl;
  final DateTime date;

  InvestmentModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.amount,
    required this.type,
    required this.title,
    required this.description,
    this.attachmentUrl = '',
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'memberId': memberId,
        'memberName': memberName,
        'amount': amount,
        'type': type,
        'title': title,
        'description': description,
        'attachmentUrl': attachmentUrl,
        'date': Timestamp.fromDate(date),
      };

  factory InvestmentModel.fromMap(Map<String, dynamic> map, String id) =>
      InvestmentModel(
        id: id,
        memberId: map['memberId'] ?? '',
        memberName: map['memberName'] ?? '',
        amount: (map['amount'] as num).toDouble(),
        type: map['type'] ?? 'cash',
        title: map['title'] ?? '',
        description: map['description'] ?? '',
        attachmentUrl: map['attachmentUrl'] ?? '',
        date: (map['date'] as Timestamp).toDate(),
      );
}
