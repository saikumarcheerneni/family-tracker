import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/database_service.dart';
import '../models/earning_model.dart';

class AddEarningScreen extends StatefulWidget {
  const AddEarningScreen({super.key});

  @override
  State<AddEarningScreen> createState() => _AddEarningScreenState();
}

class _AddEarningScreenState extends State<AddEarningScreen> {
  final _amountController = TextEditingController();
  final _sourceController = TextEditingController();
  final _descController = TextEditingController();
  final _db = DatabaseService();
  File? _attachment;
  bool _loading = false;
  DateTime _selectedDate = DateTime.now();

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
    if (_amountController.text.isEmpty || _sourceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill amount and source')));
      return;
    }
    setState(() => _loading = true);
    try {
      final user = FirebaseAuth.instance.currentUser!;
      String attachmentUrl = '';
      if (_attachment != null) {
        attachmentUrl =
            await _db.uploadAttachment(_attachment!, 'earnings');
      }
      await _db.addEarning(EarningModel(
        id: '',
        memberId: user.uid,
        memberName: user.displayName ?? 'Unknown',
        amount: double.parse(_amountController.text),
        source: _sourceController.text.trim(),
        description: _descController.text.trim(),
        attachmentUrl: attachmentUrl,
        date: _selectedDate,
      ));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Earning added!'),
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
        title: const Text('Add Earning',
            style: TextStyle(color: Color(0xFF1E3A5F))),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF1E3A5F)),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildCard([
              _buildField('Amount (\$)', _amountController,
                  type: TextInputType.number,
                  icon: Icons.attach_money),
              const SizedBox(height: 14),
              _buildField('Source', _sourceController,
                  hint: 'e.g. Salary, Business, Rent',
                  icon: Icons.work_outline),
              const SizedBox(height: 14),
              _buildField('Description (optional)', _descController,
                  icon: Icons.notes, maxLines: 2),
            ]),
            const SizedBox(height: 16),
            _buildCard([
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today,
                    color: Color(0xFF1E3A5F)),
                title: const Text('Date',
                    style: TextStyle(fontSize: 13, color: Colors.grey)),
                subtitle: Text(
                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1E3A5F)),
                ),
                trailing: TextButton(
                    onPressed: _pickDate,
                    child: const Text('Change')),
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
                        color: const Color(0xFF1E3A5F).withOpacity(0.2),
                        style: BorderStyle.solid),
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
                            Text('Tap to upload receipt or photo',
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
                    : const Text('Save Earning',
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

  Widget _buildCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _buildField(String label, TextEditingController controller,
      {String? hint,
      TextInputType? type,
      IconData? icon,
      int maxLines = 1}) {
    return TextField(
      controller: controller,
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
          borderSide:
              const BorderSide(color: Color(0xFF1E3A5F)),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _sourceController.dispose();
    _descController.dispose();
    super.dispose();
  }
}
