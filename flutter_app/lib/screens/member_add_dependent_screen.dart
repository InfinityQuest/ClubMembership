import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_client.dart';
import '../services/member_service.dart';

class MemberAddDependentScreen extends StatefulWidget {
  final int memberId;
  const MemberAddDependentScreen(
      {super.key, required this.memberId});

  @override
  State<MemberAddDependentScreen> createState() =>
      _MemberAddDependentScreenState();
}

class _MemberAddDependentScreenState
    extends State<MemberAddDependentScreen> {
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _ccCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();

  String _selectedRelationship = 'Spouse';
  bool _loading = false;
  String? _error;
  String? _success;

  final List<String> _relationships = [
    'Spouse',
    'Father',
    'Mother',
    'Son',
    'Daughter',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dobCtrl.dispose();
    _ccCtrl.dispose();
    _mobileCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _dobCtrl.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(
          () => _error = 'Full name is required');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      final client = context.read<ApiClient>();
      final service = MemberService(client);
      final now = DateTime.now();
      final today =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      await service.addMyDependent({
        'full_name': _nameCtrl.text.trim(),
        'relationship_type': _selectedRelationship,
        'dependent_start_date': today,
        if (_dobCtrl.text.trim().isNotEmpty)
          'date_of_birth': _dobCtrl.text.trim(),
        if (_ccCtrl.text.trim().isNotEmpty)
          'cc_number': _ccCtrl.text.trim(),
        if (_mobileCtrl.text.trim().isNotEmpty)
          'mobile_no': _mobileCtrl.text.trim(),
      });

      setState(() => _success =
          'Dependent request submitted. Waiting for admin approval.');
      _nameCtrl.clear();
      _dobCtrl.clear();
      _ccCtrl.clear();
      _mobileCtrl.clear();
      setState(
          () => _selectedRelationship = 'Spouse');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    bool readOnly = false,
    VoidCallback? onTap,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: Icon(icon),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Dependent'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.stretch,
          children: [
            if (_success != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin:
                    const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  border: Border.all(
                      color: Colors.green.shade300),
                  borderRadius:
                      BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.check_circle,
                            color:
                                Colors.green.shade700),
                        const SizedBox(width: 8),
                        const Text(
                          'Request Submitted',
                          style: TextStyle(
                              fontWeight:
                                  FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _success!,
                      style: TextStyle(
                          color:
                              Colors.green.shade800),
                    ),
                  ],
                ),
              ),
            if (_error != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin:
                    const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  border: Border.all(
                      color: Colors.red.shade300),
                  borderRadius:
                      BorderRadius.circular(8),
                ),
                child: Text(_error!,
                    style: TextStyle(
                        color: Colors.red.shade800)),
              ),
            Container(
              padding: const EdgeInsets.all(12),
              margin:
                  const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                border: Border.all(
                    color: Colors.blue.shade200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline,
                      color: Colors.blue.shade700,
                      size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Dependent requests require admin approval before they are activated.',
                      style: TextStyle(
                          fontSize: 12,
                          color:
                              Colors.blue.shade700),
                    ),
                  ),
                ],
              ),
            ),
            DropdownButtonFormField<String>(
              value: _selectedRelationship,
              decoration: const InputDecoration(
                labelText: 'Relationship *',
                border: OutlineInputBorder(),
                prefixIcon:
                    Icon(Icons.family_restroom),
              ),
              items: _relationships
                  .map((r) => DropdownMenuItem(
                        value: r,
                        child: Text(r),
                      ))
                  .toList(),
              onChanged: (v) => setState(
                  () => _selectedRelationship = v!),
            ),
            const SizedBox(height: 14),
            _field(_nameCtrl, 'Full Name *',
                Icons.person),
            _field(
              _dobCtrl,
              'Date of Birth',
              Icons.cake,
              readOnly: true,
              onTap: _pickDob,
            ),
            _field(
              _ccCtrl,
              'CC Number (4 digits)',
              Icons.credit_card,
              keyboard: TextInputType.number,
            ),
            _field(
              _mobileCtrl,
              'Mobile Number',
              Icons.phone,
              keyboard: TextInputType.phone,
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _loading ? null : _submit,
              icon: const Icon(Icons.send),
              label: _loading
                  ? const CircularProgressIndicator(
                      color: Colors.white)
                  : const Text(
                      'Submit for Approval',
                      style: TextStyle(fontSize: 16),
                    ),
              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    vertical: 14),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const Padding(
        padding: EdgeInsets.all(8),
        child: Text(
          'Developed by Niraj Kumar Choudhary',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: Colors.grey),
        ),
      ),
    );
  }
}