import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/database_service.dart';
import '../models/investment_model.dart';

class AddInvestmentScreen extends StatefulWidget {
  const AddInvestmentScreen({super.key});

  @override
  State<AddInvestmentScreen> createState() => _AddInvestmentScreenState();
}

class _AddInvestmentScreenState extends State<AddInvestmentScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  final _db = DatabaseService();
  String _selectedType = 'cash';
  File? _attachment;
  bool _loading = false;
  DateTime _selectedDate = DateTime.now();

  final Map<String, Map<String, dynamic>> _types = {
    'cash': {'label': 'Cash / Money', 'icon': Icons.attach_money},
    'property': {'label': 'Property / Real Estate', 'icon': Icons.home},
    'business': {'label': 'Business', 'icon': Icons.business},
    'stocks': {'label': 'Stocks / Shares', 'icon': Icons.show_chart},
  };

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _attachment = File(picked.path));
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _submit() async {
    if (_titleController.text.isEmpty || _amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill title and amount')));
      return;
    }
    setState(() => _loading = true);
    try {
      final user = FirebaseAuth.instance.currentUser!;
      String attachmentUrl = '';
      if (_attachment != null) {
        attachmentUrl =
            await _db.uploadAttachment(_attachment!, 'investments');
      }
      await _db.addInvestment(InvestmentModel(
        id: '',
        memberId: user.uid,
        memberName: user.displayName ?? 'Unknown',
        amount: double.parse(_amountController.text),
        type: _selectedType,
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        attachmentUrl: attachmentUrl,
        date: _selectedDate,
      ));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Investment added!'),
                backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Add Investment',
            style: TextStyle(color: Color(0xFF1E3A5F))),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF1E3A5F)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type selector
            _buildCard([
              const Text('Investment type',
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1E3A5F))),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _types.entries.map((e) {
                  final selected = _selectedType == e.key;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedType = e.key),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF1E3A5F)
                            : const Color(0xFF1E3A5F).withOpacity(0.06),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(e.value['icon'] as IconData,
                              size: 16,
                              color: selected
                                  ? Colors.white
                                  : const Color(0xFF1E3A5F)),
                          const SizedBox(width: 6),
                          Text(e.value['label'] as String,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: selected
                                      ? Colors.white
                                      : const Color(0xFF1E3A5F),
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ]),
            const SizedBox(height: 16),
            _buildCard([
              _buildField('Title', _titleController,
                  hint: 'e.g. Apartment in City Center',
                  icon: Icons.label_outline),
              const SizedBox(height: 14),
              _buildField('Amount (\$)', _amountController,
                  type: TextInputType.number,
                  icon: Icons.attach_money),
              const SizedBox(height: 14),
              _buildField('Notes (optional)', _descController,
                  icon: Icons.notes, maxLines: 2),
            ]),
            const SizedBox(height: 16),
            _buildCard([
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today,
                    color: Color(0xFF1E3A5F)),
                title: const Text('Investment date',
                    style: TextStyle(fontSize: 13, color: Colors.grey)),
                subtitle: Text(
                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1E3A5F)),
                ),
                trailing: TextButton(
                    onPressed: _pickDate, child: const Text('Change')),
              ),
            ]),
            const SizedBox(height: 16),
            _buildCard([
              const Text('Proof / Attachment',
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1E3A5F))),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A5F).withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFF1E3A5F).withOpacity(0.2)),
                  ),
                  child: _attachment != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(_attachment!, fit: BoxFit.cover))
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.upload_file,
                                color: Color(0xFF1E3A5F), size: 32),
                            SizedBox(height: 6),
                            Text('Upload contract, receipt or photo',
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                ),
              ),
            ]),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A5F),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Investment',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: children),
      );

  Widget _buildField(String label, TextEditingController c,
      {String? hint, TextInputType? type, IconData? icon, int maxLines = 1}) {
    return TextField(
      controller: c,
      keyboardType: type,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null
            ? Icon(icon, color: const Color(0xFF1E3A5F), size: 20)
            : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF1E3A5F)),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }
}
