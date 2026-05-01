import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/app_config.dart';
import '../models/auth_state.dart';
import '../services/api_client.dart';
import '../services/member_service.dart';
import 'member_qr_screen.dart';
import 'member_notifications_screen.dart';
import 'member_add_dependent_screen.dart';

class MemberHomeScreen extends StatefulWidget {
  const MemberHomeScreen({super.key});

  @override
  State<MemberHomeScreen> createState() =>
      _MemberHomeScreenState();
}

class _MemberHomeScreenState
    extends State<MemberHomeScreen> {
  Map<String, dynamic>? _profile;
  bool _loading = true;
  String? _error;
  bool _uploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = context.read<ApiClient>();
      final service = MemberService(client);
      final res = await service.getMyProfile();
      setState(() => _profile = res);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickAndUploadPhoto(
      ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() => _uploadingPhoto = true);
    try {
      final client = context.read<ApiClient>();
      final service = MemberService(client);
      await service.uploadMyPhoto(File(picked.path));
      await _loadProfile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Photo updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
                    mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndUploadPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndUploadPhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoAvatar() {
    final photoPath = _profile?['profile_photo_path'];
    final name = _profile?['full_name'] ?? 'M';
    final personId = _profile?['person_id'];

    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: Colors.indigo.shade100,
          backgroundImage: (photoPath != null &&
                  personId != null)
              ? NetworkImage(
                  '${AppConfig.apiBaseUrl}/members/$personId/photo')
              : null,
          child: (photoPath == null)
              ? Text(
                  name[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo.shade800,
                  ),
                )
              : null,
        ),
        GestureDetector(
          onTap: _showPhotoOptions,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.indigo,
              shape: BoxShape.circle,
              border: Border.all(
                  color: Colors.white, width: 2),
            ),
            child: _uploadingPhoto
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white))
                : const Icon(Icons.camera_alt,
                    size: 14, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _infoRow(
      IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Text('$label: ',
              style: const TextStyle(color: Colors.grey)),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    final p = _profile!;
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildPhotoAvatar(),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        p['full_name'] ?? '',
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p['is_employee'] == true
                            ? 'Employee'
                            : 'Member',
                        style: TextStyle(
                            color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4),
                        decoration: BoxDecoration(
                          color: p['is_active'] == true
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                        child: Text(
                          p['is_active'] == true
                              ? 'Active'
                              : 'Inactive',
                          style: TextStyle(
                            color: p['is_active'] == true
                                ? Colors.green.shade800
                                : Colors.red.shade800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _infoRow(Icons.badge, 'Employee Code',
                p['employee_code'] ?? '-'),
            _infoRow(Icons.credit_card, 'CC Number',
                p['cc_number'] ?? '-'),
            _infoRow(Icons.cake, 'Age',
                '${p['age'] ?? '-'} years'),
            _infoRow(Icons.phone, 'Mobile',
                p['mobile_no'] ?? '-'),
            _infoRow(Icons.message, 'WhatsApp',
                p['whatsapp_no'] ?? '-'),
            _infoRow(Icons.email, 'Email',
                p['email'] ?? '-'),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberships() {
    final memberships =
        _profile!['memberships'] as List? ?? [];
    if (memberships.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text('Memberships',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
        ),
        ...memberships.map<Widget>((m) {
          final facilities =
              m['facilities'] as List? ?? [];
          return Card(
            margin: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 6),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(m['membership_type'] ?? '',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2),
                        decoration: BoxDecoration(
                          color: m['status'] == 'Active'
                              ? Colors.green.shade100
                              : Colors.orange.shade100,
                          borderRadius:
                              BorderRadius.circular(8),
                        ),
                        child: Text(m['status'] ?? '',
                            style: TextStyle(
                                color:
                                    m['status'] == 'Active'
                                        ? Colors
                                            .green.shade800
                                        : Colors.orange
                                            .shade800,
                                fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('From: ${m['start_date']}'),
                  Text(
                      'To: ${m['end_date'] ?? 'Open ended'}'),
                  if (facilities.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Text('Facilities:',
                        style: TextStyle(
                            fontWeight: FontWeight.w600)),
                    ...facilities.map<Widget>((f) =>
                        Padding(
                          padding: const EdgeInsets.only(
                              top: 4, left: 8),
                          child: Row(
                            children: [
                              Icon(
                                Icons.fitness_center,
                                size: 16,
                                color:
                                    f['is_active'] == true
                                        ? Colors.green
                                        : Colors.grey,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${f['facility_name']} | '
                                  '${f['is_active'] == true ? 'Active' : 'Inactive'} | '
                                  'Valid upto: ${f['valid_upto'] ?? '-'}',
                                  style: const TextStyle(
                                      fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDependents() {
    final dependents =
        _profile!['dependents'] as List? ?? [];
    if (dependents.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Text('Dependents',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              TextButton.icon(
                icon: const Icon(Icons.person_add,
                    size: 16),
                label: const Text('Add'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        MemberAddDependentScreen(
                      memberId:
                          _profile!['person_id'] as int,
                    ),
                  ),
                ).then((_) => _loadProfile()),
              ),
            ],
          ),
        ),
        ...dependents.map<Widget>((d) {
          final depId = d['dependent_id'] as int?;
          final photoPath =
              d['profile_photo_path'] as String?;
          return Card(
            margin: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.teal.shade100,
                backgroundImage: (photoPath != null &&
                        depId != null)
                    ? NetworkImage(
                        '${AppConfig.apiBaseUrl}/members/$depId/photo')
                    : null,
                child: (photoPath == null)
                    ? Text(
                        (d['full_name'] as String? ??
                            'D')[0]
                            .toUpperCase(),
                        style: TextStyle(
                            color: Colors.teal.shade800,
                            fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
              title: Text(d['full_name'] ?? '',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600)),
              subtitle: Text(
                '${d['relationship_type']} | Age: ${d['age'] ?? '-'}',
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: d['is_active'] == true
                      ? Colors.green.shade100
                      : Colors.red.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  d['is_active'] == true
                      ? 'Active'
                      : 'Inactive',
                  style: TextStyle(
                      color: d['is_active'] == true
                          ? Colors.green.shade800
                          : Colors.red.shade800,
                      fontSize: 11),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Member Home'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            tooltip: 'Notifications',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const MemberNotificationsScreen(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.qr_code),
            tooltip: 'My QR',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MemberQrScreen(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadProfile,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => auth.logout(),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error,
                          color: Colors.red, size: 48),
                      const SizedBox(height: 12),
                      Text(_error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.red)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                          onPressed: _loadProfile,
                          child: const Text('Retry')),
                    ],
                  ),
                )
              : _profile == null
                  ? const Center(
                      child: Text('No profile found'))
                  : ListView(
                      children: [
                        _buildProfileCard(),
                        _buildMemberships(),
                        _buildDependents(),
                        const SizedBox(height: 80),
                      ],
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