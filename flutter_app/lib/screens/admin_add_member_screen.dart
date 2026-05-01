import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_client.dart';
import '../services/admin_service.dart';

class AdminAddMemberScreen extends StatefulWidget {
  const AdminAddMemberScreen({super.key});

  @override
  State<AdminAddMemberScreen> createState() =>
      _AdminAddMemberScreenState();
}

class _AdminAddMemberScreenState
    extends State<AdminAddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _empCodeCtrl = TextEditingController();
  final _ccCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  bool _isEmployee = false;
  bool _loading = false;
  String? _error;
  String? _success;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dobCtrl.dispose();
    _empCodeCtrl.dispose();
    _ccCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _mobileCtrl.dispose();
    _whatsappCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1990),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _dobCtrl.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      final client = context.read<ApiClient>();
      final service = AdminService(client);
      final body = <String, dynamic>{
        'full_name': _nameCtrl.text.trim(),
        'is_employee': _isEmployee,
        if (_dobCtrl.text.trim().isNotEmpty)
          'date_of_birth': _dobCtrl.text.trim(),
        if (_empCodeCtrl.text.trim().isNotEmpty)
          'employee_code': _empCodeCtrl.text.trim(),
        if (_ccCtrl.text.trim().isNotEmpty)
          'cc_number': _ccCtrl.text.trim(),
        if (_usernameCtrl.text.trim().isNotEmpty)
          'username': _usernameCtrl.text.trim(),
        if (_passwordCtrl.text.trim().isNotEmpty)
          'password': _passwordCtrl.text.trim(),
        if (_mobileCtrl.text.trim().isNotEmpty)
          'mobile_no': _mobileCtrl.text.trim(),
        if (_whatsappCtrl.text.trim().isNotEmpty)
          'whatsapp_no': _whatsappCtrl.text.trim(),
        if (_emailCtrl.text.trim().isNotEmpty)
          'email': _emailCtrl.text.trim(),
      };
      final res = await service.createMember(body);
      setState(() {
        _success =
            'Member ${res['full_name']} added with ID ${res['id']}';
      });
      _formKey.currentState!.reset();
      for (final c in [
        _nameCtrl, _dobCtrl, _empCodeCtrl, _ccCtrl,
        _usernameCtrl, _passwordCtrl, _mobileCtrl,
        _whatsappCtrl, _emailCtrl,
      ]) {
        c.clear();
      }
      setState(() => _isEmployee = false);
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
    bool obscure = false,
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
    VoidCallback? onTap,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: ctrl,
        obscureText: obscure,
        keyboardType: keyboard,
        readOnly: readOnly,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: Icon(icon),
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Member'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_success != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    border:
                        Border.all(color: Colors.green.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _success!,
                    style:
                        TextStyle(color: Colors.green.shade800),
                  ),
                ),
              if (_error != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    border: Border.all(color: Colors.red.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(color: Colors.red.shade800),
                  ),
                ),
              SwitchListTile(
                title: const Text('Is Employee'),
                subtitle: const Text(
                    'Turn on if this is an employee member'),
                value: _isEmployee,
                activeColor: Colors.teal,
                onChanged: (v) => setState(() => _isEmployee = v),
              ),
              const SizedBox(height: 8),
              _field(
                _nameCtrl,
                'Full Name *',
                Icons.person,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Full name is required'
                    : null,
              ),
              _field(
                _dobCtrl,
                'Date of Birth (YYYY-MM-DD)',
                Icons.cake,
                readOnly: true,
                onTap: _pickDate,
              ),
              if (_isEmployee)
                _field(
                  _empCodeCtrl,
                  'Employee Code (6-8 digits)',
                  Icons.badge,
                  keyboard: TextInputType.number,
                ),
              _field(
                _ccCtrl,
                'CC Number (4 digits)',
                Icons.credit_card,
                keyboard: TextInputType.number,
              ),
              _field(
                _usernameCtrl,
                'Username (for app login)',
                Icons.account_circle,
              ),
              _field(
                _passwordCtrl,
                'Password (default: employee code)',
                Icons.lock,
                obscure: true,
              ),
              _field(
                _mobileCtrl,
                'Mobile Number',
                Icons.phone,
                keyboard: TextInputType.phone,
              ),
              _field(
                _whatsappCtrl,
                'WhatsApp Number',
                Icons.message,
                keyboard: TextInputType.phone,
              ),
              _field(
                _emailCtrl,
                'Email',
                Icons.email,
                keyboard: TextInputType.emailAddress,
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _loading
                    ? const CircularProgressIndicator(
                        color: Colors.white)
                    : const Text(
                        'Add Member',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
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