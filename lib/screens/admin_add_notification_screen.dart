import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_client.dart';
import '../services/admin_service.dart';

class AdminAddNotificationScreen extends StatefulWidget {
  const AdminAddNotificationScreen({super.key});

  @override
  State<AdminAddNotificationScreen> createState() =>
      _AdminAddNotificationScreenState();
}

class _AdminAddNotificationScreenState
    extends State<AdminAddNotificationScreen> {
  final _titleCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  final _personIdCtrl = TextEditingController();

  bool _isBroadcast = true;
  bool _loading = false;
  String? _error;
  String? _success;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _messageCtrl.dispose();
    _personIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Title is required');
      return;
    }
    if (!_isBroadcast && _personIdCtrl.text.trim().isEmpty) {
      setState(() => _error =
          'Person ID is required for targeted notification');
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
      final body = <String, dynamic>{
        'title': _titleCtrl.text.trim(),
        'is_broadcast': _isBroadcast,
        if (_messageCtrl.text.trim().isNotEmpty)
          'message': _messageCtrl.text.trim(),
        if (!_isBroadcast &&
            _personIdCtrl.text.trim().isNotEmpty)
          'target_person_id':
              int.parse(_personIdCtrl.text.trim()),
      };
      await service.createNotification(body);
      setState(() => _success = 'Notification sent successfully');
      _titleCtrl.clear();
      _messageCtrl.clear();
      _personIdCtrl.clear();
      setState(() => _isBroadcast = true);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Notification'),
        backgroundColor: Colors.amber.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_success != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  border: Border.all(color: Colors.green.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_success!,
                    style:
                        TextStyle(color: Colors.green.shade800)),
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
                child: Text(_error!,
                    style:
                        TextStyle(color: Colors.red.shade800)),
              ),
            SwitchListTile(
              title: const Text('Broadcast to All Members'),
              subtitle: const Text(
                  'Send to all or target a specific member'),
              value: _isBroadcast,
              activeColor: Colors.amber.shade700,
              onChanged: (v) =>
                  setState(() => _isBroadcast = v),
            ),
            if (!_isBroadcast) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: _personIdCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Target Person ID',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
            ],
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Title *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _messageCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Message (optional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.message),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loading ? null : _submit,
              icon: const Icon(Icons.send),
              label: _loading
                  ? const CircularProgressIndicator(
                      color: Colors.white)
                  : const Text('Send Notification',
                      style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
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