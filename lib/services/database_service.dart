import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/earning_model.dart';
import '../models/investment_model.dart';
import '../models/plan_model.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ─── EARNINGS ───────────────────────────────────────────

  Future<void> addEarning(EarningModel earning) async {
    await _db.collection('earnings').add(earning.toMap());
  }

  Stream<List<EarningModel>> getEarnings() {
    return _db
        .collection('earnings')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => EarningModel.fromMap(d.data(), d.id)).toList());
  }

  Future<void> deleteEarning(String id) async {
    await _db.collection('earnings').doc(id).delete();
  }

  // ─── INVESTMENTS ─────────────────────────────────────────

  Future<void> addInvestment(InvestmentModel investment) async {
    await _db.collection('investments').add(investment.toMap());
  }

  Stream<List<InvestmentModel>> getInvestments() {
    return _db
        .collection('investments')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => InvestmentModel.fromMap(d.data(), d.id))
            .toList());
  }

  Future<void> deleteInvestment(String id) async {
    await _db.collection('investments').doc(id).delete();
  }

  // ─── FUTURE PLANS ────────────────────────────────────────

  Future<void> addPlan(PlanModel plan) async {
    await _db.collection('plans').add(plan.toMap());
  }

  Stream<List<PlanModel>> getPlans() {
    return _db
        .collection('plans')
        .orderBy('targetDate')
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => PlanModel.fromMap(d.data(), d.id)).toList());
  }

  Future<void> updatePlanStatus(String id, String status) async {
    await _db.collection('plans').doc(id).update({'status': status});
  }

  Future<void> deletePlan(String id) async {
    await _db.collection('plans').doc(id).delete();
  }

  // ─── MEMBERS ─────────────────────────────────────────────

  Stream<List<Map<String, dynamic>>> getMembers() {
    return _db.collection('members').snapshots().map((snap) =>
        snap.docs.map((d) => {...d.data(), 'id': d.id}).toList());
  }

  // ─── FILE UPLOAD ─────────────────────────────────────────

  Future<String> uploadAttachment(File file, String folder) async {
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
    final ref = _storage.ref().child('$folder/$fileName');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  // ─── DASHBOARD TOTALS ────────────────────────────────────

  Future<Map<String, double>> getDashboardTotals() async {
    double totalEarnings = 0;
    double totalInvestments = 0;

    final earnings = await _db.collection('earnings').get();
    for (var doc in earnings.docs) {
      totalEarnings += (doc.data()['amount'] as num).toDouble();
    }

    final investments = await _db.collection('investments').get();
    for (var doc in investments.docs) {
      totalInvestments += (doc.data()['amount'] as num).toDouble();
    }

    return {
      'earnings': totalEarnings,
      'investments': totalInvestments,
      'balance': totalEarnings - totalInvestments,
    };
  }
}
