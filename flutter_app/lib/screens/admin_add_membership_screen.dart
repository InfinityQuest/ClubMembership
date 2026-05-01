import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_client.dart';
import '../services/admin_service.dart';

class AdminAddMembershipScreen extends StatefulWidget {
  const AdminAddMembershipScreen({super.key});

  @override
  State<AdminAddMembershipScreen> createState() =>
      _AdminAddMembershipScreenState();
}

class _AdminAddMembershipScreenState
    extends State<AdminAddMembershipScreen> {
  final _personIdCtrl = TextEditingController();
  final _typeCtrl = TextEditingController();
  final _startCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _validFromCtrl = TextEditingController();
  final _validUptoCtrl = TextEditingController();

  List<dynamic> _facilities = [];
  int? _selectedFacilityId;
  bool _loading = false;
  bool _facilitiesLoading = false;
  String? _error;
  String? _success;

  @override
  void initState() {
    super.initState();
    _loadFacilities();
  }

  @override
  void dispose() {
    _personIdCtrl.dispose();
    _typeCtrl.dispose();
    _startCtrl.dispose();
    _remarksCtrl.dispose();
    _validFromCtrl.dispose();
    _validUptoCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadFacilities() async {
    setState(() => _facilitiesLoading = true);
    try {
      final client = context.read<ApiClient>();
      final service = AdminService(client);
      final res = await service.getAllFacilities();
      setState(() => _facilities = res);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _facilitiesLoading = false);
    }
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
    );
    if (picked != null) {
      ctrl.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _submitMembership() async {
    if (_personIdCtrl.text.trim().isEmpty ||
        _typeCtrl.text.trim().isEmpty ||
        _startCtrl.text.trim().isEmpty) {
      setState(() => _error =
          'Person ID, type and start date are required');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      final client = context.read<ApiClient>();
      final service = AdminService(client);
      final res = await service.createMembership({
        'person_id': int.parse(_personIdCtrl.text.trim()),
        'membership_type': _typeCtrl.text.trim(),
        'start_date': _startCtrl.text.trim(),
        'status': 'Active',
        if (_remarksCtrl.text.trim().isNotEmpty)
          'remarks': _remarksCtrl.text.trim(),
      });
      setState(() => _success =
          'Membership created with ID ${res['id']}');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitFacilityAccess() async {
    if (_personIdCtrl.text.trim().isEmpty ||
        _selectedFacilityId == null ||
        _validFromCtrl.text.trim().isEmpty) {
      setState(() => _error =
          'Person ID, facility and valid from date are required');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      final client = context.read<ApiClient>();
      final service = AdminService(client);
      final memberData =
          await service.getMember(
              int.parse(_personIdCtrl.text.trim()));
      final membershipList =
          memberData['memberships'] as List? ?? [];
      if (membershipList.isEmpty) {
        setState(() => _error =
            'No active membership found. Create a membership first.');
        setState(() => _loading = false);
        return;
      }
      final membershipId =
          membershipList.first['membership_id'] as int;

      final res = await service.addFacilityAccess({
        'membership_id': membershipId,
        'facility_id': _selectedFacilityId,
        'is_active': true,
        'valid_from': _validFromCtrl.text.trim(),
        if (_validUptoCtrl.text.trim().isNotEmpty)
          'valid_upto': _validUptoCtrl.text.trim(),
      });
      setState(() =>
          _success = 'Facility access added with ID ${res['id']}');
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
    TextInputType keyboard = TextInputType.text,
    VoidCallback? onTap,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: ctrl,
        keyboardType: keyboard,
        readOnly: readOnly,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: Icon(icon),
        ),
      ),
    );
  }

  Widget _statusBox(String? msg, bool isError) {
    if (msg == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isError
            ? Colors.red.shade50
            : Colors.green.shade50,
        border: Border.all(
          color: isError
              ? Colors.red.shade300
              : Colors.green.shade300,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        msg,
        style: TextStyle(
          color: isError
              ? Colors.red.shade800
              : Colors.green.shade800,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Membership / Facility'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _statusBox(_error, true),
            _statusBox(_success, false),

            // ── Person ID ──────────────────────────────
            _field(
              _personIdCtrl,
              'Person ID (from backend)',
              Icons.badge,
              keyboard: TextInputType.number,
            ),

            const Divider(height: 32),
            const Text(
              'Step 1: Create Membership',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.purple,
              ),
            ),
            const SizedBox(height: 12),
            _field(
              _typeCtrl,
              'Membership Type (e.g. Employee)',
              Icons.card_membership,
            ),
            _field(
              _startCtrl,
              'Start Date',
              Icons.calendar_today,
              readOnly: true,
              onTap: () => _pickDate(_startCtrl),
            ),
            _field(
              _remarksCtrl,
              'Remarks (optional)',
              Icons.note,
            ),
            ElevatedButton(
              onPressed: _loading ? null : _submitMembership,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _loading
                  ? const CircularProgressIndicator(
                      color: Colors.white)
                  : const Text('Create Membership'),
            ),

            const Divider(height: 32),
            const Text(
              'Step 2: Assign Facility',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.purple,
              ),
            ),
            const SizedBox(height: 12),
            _facilitiesLoading
                ? const Center(child: CircularProgressIndicator())
                : DropdownButtonFormField<int>(
                    value: _selectedFacilityId,
                    decoration: const InputDecoration(
                      labelText: 'Select Facility',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.fitness_center),
                    ),
                    items: _facilities
                        .where((f) =>
                            f['is_active'] == true &&
                            f['deleted_at'] == null)
                        .map<DropdownMenuItem<int>>((f) {
                      return DropdownMenuItem<int>(
                        value: f['id'] as int,
                        child: Text(f['name'] as String),
                      );
                    }).toList(),
                    onChanged: (v) =>
                        setState(() => _selectedFacilityId = v),
                  ),
            const SizedBox(height: 14),
            _field(
              _validFromCtrl,
              'Valid From',
              Icons.calendar_today,
              readOnly: true,
              onTap: () => _pickDate(_validFromCtrl),
            ),
            _field(
              _validUptoCtrl,
              'Valid Upto (optional)',
              Icons.event,
              readOnly: true,
              onTap: () => _pickDate(_validUptoCtrl),
            ),
            ElevatedButton(
              onPressed: _loading ? null : _submitFacilityAccess,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _loading
                  ? const CircularProgressIndicator(
                      color: Colors.white)
                  : const Text('Assign Facility Access'),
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