import 'package:cloud_firestore/cloud_firestore.dart';

class EarningModel {
  final String id;
  final String memberId;
  final String memberName;
  final double amount;
  final String source;
  final String description;
  final String attachmentUrl;
  final DateTime date;

  EarningModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.amount,
    required this.source,
    required this.description,
    this.attachmentUrl = '',
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'memberId': memberId,
        'memberName': memberName,
        'amount': amount,
        'source': source,
        'description': description,
        'attachmentUrl': attachmentUrl,
        'date': Timestamp.fromDate(date),
      };

  factory EarningModel.fromMap(Map<String, dynamic> map, String id) =>
      EarningModel(
        id: id,
        memberId: map['memberId'] ?? '',
        memberName: map['memberName'] ?? '',
        amount: (map['amount'] as num).toDouble(),
        source: map['source'] ?? '',
        description: map['description'] ?? '',
        attachmentUrl: map['attachmentUrl'] ?? '',
        date: (map['date'] as Timestamp).toDate(),
      );
}
