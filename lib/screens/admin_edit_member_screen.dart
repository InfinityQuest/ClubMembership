import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_client.dart';
import '../services/admin_service.dart';

class AdminEditMemberScreen extends StatefulWidget {
  final int personId;
  const AdminEditMemberScreen({super.key, required this.personId});

  @override
  State<AdminEditMemberScreen> createState() =>
      _AdminEditMemberScreenState();
}

class _AdminEditMemberScreenState
    extends State<AdminEditMemberScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic>? _profile;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadProfile();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = context.read<ApiClient>();
      final service = AdminService(client);
      final res = await service.getMember(widget.personId);
      setState(() => _profile = res);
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
        title: Text(_profile != null
            ? 'Edit: ${_profile!['full_name']}'
            : 'Edit Member'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProfile,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.person), text: 'Details'),
            Tab(icon: Icon(Icons.fitness_center), text: 'Facilities'),
            Tab(icon: Icon(Icons.family_restroom), text: 'Dependents'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_error!,
                          style:
                              const TextStyle(color: Colors.red)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                          onPressed: _loadProfile,
                          child: const Text('Retry')),
                    ],
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _EditDetailsTab(
                      profile: _profile!,
                      onSaved: _loadProfile,
                    ),
                    _EditFacilitiesTab(
                      profile: _profile!,
                      onSaved: _loadProfile,
                    ),
                    _EditDependentsTab(
                      profile: _profile!,
                      onSaved: _loadProfile,
                    ),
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

// ─────────────────────────────────────────────
// Tab 1: Edit Member Details
// ─────────────────────────────────────────────

class _EditDetailsTab extends StatefulWidget {
  final Map<String, dynamic> profile;
  final VoidCallback onSaved;

  const _EditDetailsTab(
      {required this.profile, required this.onSaved});

  @override
  State<_EditDetailsTab> createState() => _EditDetailsTabState();
}

class _EditDetailsTabState extends State<_EditDetailsTab> {
  late TextEditingController _nameCtrl;
  late TextEditingController _dobCtrl;
  late TextEditingController _mobileCtrl;
  late TextEditingController _whatsappCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _ccCtrl;
  late TextEditingController _empCodeCtrl;
  late bool _isActive;

  bool _loading = false;
  String? _error;
  String? _success;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _nameCtrl =
        TextEditingController(text: p['full_name'] ?? '');
    _dobCtrl =
        TextEditingController(text: p['date_of_birth'] ?? '');
    _mobileCtrl =
        TextEditingController(text: p['mobile_no'] ?? '');
    _whatsappCtrl =
        TextEditingController(text: p['whatsapp_no'] ?? '');
    _emailCtrl =
        TextEditingController(text: p['email'] ?? '');
    _ccCtrl =
        TextEditingController(text: p['cc_number'] ?? '');
    _empCodeCtrl =
        TextEditingController(text: p['employee_code'] ?? '');
    _isActive = p['is_active'] == true;
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl, _dobCtrl, _mobileCtrl,
      _whatsappCtrl, _emailCtrl, _ccCtrl, _empCodeCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1985),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _dobCtrl.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _save() async {
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      final client = context.read<ApiClient>();
      final service = AdminService(client);
      final body = <String, dynamic>{
        if (_nameCtrl.text.trim().isNotEmpty)
          'full_name': _nameCtrl.text.trim(),
        if (_dobCtrl.text.trim().isNotEmpty)
          'date_of_birth': _dobCtrl.text.trim(),
        if (_mobileCtrl.text.trim().isNotEmpty)
          'mobile_no': _mobileCtrl.text.trim(),
        if (_whatsappCtrl.text.trim().isNotEmpty)
          'whatsapp_no': _whatsappCtrl.text.trim(),
        if (_emailCtrl.text.trim().isNotEmpty)
          'email': _emailCtrl.text.trim(),
        if (_ccCtrl.text.trim().isNotEmpty)
          'cc_number': _ccCtrl.text.trim(),
        if (_empCodeCtrl.text.trim().isNotEmpty)
          'employee_code': _empCodeCtrl.text.trim(),
        'is_active': _isActive,
      };
      await service.updateMember(
          widget.profile['person_id'] as int, body);
      setState(
          () => _success = 'Member details updated successfully');
      widget.onSaved();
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_success != null)
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                border:
                    Border.all(color: Colors.green.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_success!,
                  style:
                      TextStyle(color: Colors.green.shade800)),
            ),
          if (_error != null)
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                border: Border.all(color: Colors.red.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_error!,
                  style: TextStyle(color: Colors.red.shade800)),
            ),
          SwitchListTile(
            title: const Text('Active Status'),
            subtitle: Text(
                _isActive ? 'Member is active' : 'Member is inactive'),
            value: _isActive,
            activeColor: Colors.indigo,
            onChanged: (v) => setState(() => _isActive = v),
          ),
          const Divider(height: 20),
          _field(_nameCtrl, 'Full Name', Icons.person),
          _field(
            _dobCtrl,
            'Date of Birth',
            Icons.cake,
            readOnly: true,
            onTap: _pickDate,
          ),
          _field(
            _empCodeCtrl,
            'Employee Code',
            Icons.badge,
            keyboard: TextInputType.number,
          ),
          _field(
            _ccCtrl,
            'CC Number',
            Icons.credit_card,
            keyboard: TextInputType.number,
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
          ElevatedButton.icon(
            onPressed: _loading ? null : _save,
            icon: const Icon(Icons.save),
            label: _loading
                ? const CircularProgressIndicator(
                    color: Colors.white)
                : const Text('Save Changes',
                    style: TextStyle(fontSize: 16)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Tab 2: Edit Facility Access
// ─────────────────────────────────────────────

class _EditFacilitiesTab extends StatefulWidget {
  final Map<String, dynamic> profile;
  final VoidCallback onSaved;

  const _EditFacilitiesTab(
      {required this.profile, required this.onSaved});

  @override
  State<_EditFacilitiesTab> createState() =>
      _EditFacilitiesTabState();
}

class _EditFacilitiesTabState
    extends State<_EditFacilitiesTab> {
  bool _loading = false;
  String? _error;
  String? _success;

  Future<void> _updateValidUpto(
    int accessId,
    String currentValidUpto,
  ) async {
    final ctrl = TextEditingController(text: currentValidUpto);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(currentValidUpto) ??
          DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2040),
    );
    if (picked == null) return;

    final newDate =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';

    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });

    try {
      final client = context.read<ApiClient>();
      final service = AdminService(client);
      await service.updateFacilityAccess(accessId, {
        'valid_upto': newDate,
      });
      setState(() =>
          _success = 'Validity updated to $newDate');
      widget.onSaved();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
    ctrl.dispose();
  }

  Future<void> _toggleFacilityAccess(
      int accessId, bool currentStatus) async {
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      final client = context.read<ApiClient>();
      final service = AdminService(client);
      await service.updateFacilityAccess(accessId, {
        'is_active': !currentStatus,
      });
      setState(() => _success = !currentStatus
          ? 'Facility activated'
          : 'Facility deactivated');
      widget.onSaved();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final memberships =
        widget.profile['memberships'] as List? ?? [];

    final allAccess = <Map<String, dynamic>>[];
    for (final m in memberships) {
      final facilities = m['facilities'] as List? ?? [];
      for (final f in facilities) {
        allAccess.add({
          ...(f as Map<String, dynamic>),
          'membership_type': m['membership_type'],
        });
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_success != null)
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                border:
                    Border.all(color: Colors.green.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_success!,
                  style:
                      TextStyle(color: Colors.green.shade800)),
            ),
          if (_error != null)
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                border:
                    Border.all(color: Colors.red.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_error!,
                  style:
                      TextStyle(color: Colors.red.shade800)),
            ),
          if (_loading)
            const Center(child: CircularProgressIndicator()),
          if (allAccess.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No facility access records found for this member.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ...allAccess.map<Widget>((f) {
              final accessId = f['facility_access_id'] as int?;
              final isActive = f['is_active'] == true;
              final isPaused = f['is_paused'] == true;
              final name =
                  f['facility_name'] as String? ?? '';
              final validUpto =
                  f['valid_upto'] as String? ?? '';
              final validFrom =
                  f['valid_from'] as String? ?? '';

              Color statusColor;
              String statusText;
              if (!isActive) {
                statusColor = Colors.red;
                statusText = 'Inactive';
              } else if (isPaused) {
                statusColor = Colors.orange;
                statusText = 'Paused';
              } else {
                statusColor = Colors.green;
                statusText = 'Active';
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            padding:
                                const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor
                                  .withOpacity(0.1),
                              border: Border.all(
                                  color: statusColor),
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                            child: Text(
                              statusText,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text('From: $validFrom',
                          style: const TextStyle(
                              color: Colors.grey)),
                      Text(
                        'Valid upto: ${validUpto.isNotEmpty ? validUpto : 'Not set'}',
                        style: TextStyle(
                          color: validUpto.isNotEmpty
                              ? Colors.indigo
                              : Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(
                                  Icons.calendar_today,
                                  size: 16),
                              label: const Text(
                                  'Update Validity'),
                              onPressed: accessId == null
                                  ? null
                                  : () =>
                                      _updateValidUpto(
                                          accessId,
                                          validUpto),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: Icon(
                                isActive
                                    ? Icons.pause
                                    : Icons.play_arrow,
                                size: 16,
                                color: isActive
                                    ? Colors.orange
                                    : Colors.green,
                              ),
                              label: Text(
                                isActive
                                    ? 'Deactivate'
                                    : 'Activate',
                                style: TextStyle(
                                  color: isActive
                                      ? Colors.orange
                                      : Colors.green,
                                ),
                              ),
                              onPressed: accessId == null
                                  ? null
                                  : () =>
                                      _toggleFacilityAccess(
                                          accessId,
                                          isActive),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Tab 3: Edit Dependents
// ─────────────────────────────────────────────

class _EditDependentsTab extends StatefulWidget {
  final Map<String, dynamic> profile;
  final VoidCallback onSaved;

  const _EditDependentsTab(
      {required this.profile, required this.onSaved});

  @override
  State<_EditDependentsTab> createState() =>
      _EditDependentsTabState();
}

class _EditDependentsTabState
    extends State<_EditDependentsTab> {
  bool _loading = false;
  String? _error;
  String? _success;

  // Add dependent form
  final _depNameCtrl = TextEditingController();
  final _depDobCtrl = TextEditingController();
  final _depCcCtrl = TextEditingController();
  final _depMobileCtrl = TextEditingController();
  String _selectedRelationship = 'Spouse';

  final List<String> _relationships = [
    'Spouse',
    'Father',
    'Mother',
    'Son',
    'Daughter',
  ];

  @override
  void dispose() {
    _depNameCtrl.dispose();
    _depDobCtrl.dispose();
    _depCcCtrl.dispose();
    _depMobileCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDepDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _depDobCtrl.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _deleteDependent(int linkId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Dependent'),
        content: const Text(
            'Are you sure you want to remove this dependent?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      final client = context.read<ApiClient>();
      final service = AdminService(client);
      await service.deleteDependent(linkId);
      setState(() => _success = 'Dependent removed');
      widget.onSaved();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addDependent() async {
    if (_depNameCtrl.text.trim().isEmpty) {
      setState(
          () => _error = 'Dependent name is required');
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

      // Step 1: Create person for dependent
      final depPersonBody = <String, dynamic>{
        'full_name': _depNameCtrl.text.trim(),
        'is_employee': false,
        if (_depDobCtrl.text.trim().isNotEmpty)
          'date_of_birth': _depDobCtrl.text.trim(),
        if (_depCcCtrl.text.trim().isNotEmpty)
          'cc_number': _depCcCtrl.text.trim(),
        if (_depMobileCtrl.text.trim().isNotEmpty)
          'mobile_no': _depMobileCtrl.text.trim(),
      };
      final depPerson =
          await service.createMember(depPersonBody);
      final depPersonId = depPerson['id'] as int;

      // Step 2: Link as dependent
      final now = DateTime.now();
      final today =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      await service.addDependent({
        'member_person_id':
            widget.profile['person_id'] as int,
        'dependent_person_id': depPersonId,
        'relationship_type': _selectedRelationship,
        'dependent_start_date': today,
      });

      setState(() => _success =
          'Dependent ${_depNameCtrl.text.trim()} added successfully');
      _depNameCtrl.clear();
      _depDobCtrl.clear();
      _depCcCtrl.clear();
      _depMobileCtrl.clear();
      setState(() => _selectedRelationship = 'Spouse');
      widget.onSaved();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dependents =
        widget.profile['dependents'] as List? ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_success != null)
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                border:
                    Border.all(color: Colors.green.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_success!,
                  style:
                      TextStyle(color: Colors.green.shade800)),
            ),
          if (_error != null)
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                border:
                    Border.all(color: Colors.red.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_error!,
                  style:
                      TextStyle(color: Colors.red.shade800)),
            ),

          // ── Existing dependents ───────────────
          const Text(
            'Current Dependents',
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (dependents.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No dependents added yet',
                    style: TextStyle(color: Colors.grey)),
              ),
            )
          else
            ...dependents.map<Widget>((d) {
              final linkId =
                  d['dependent_link_id'] as int?;
              final isActive = d['is_active'] == true;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.teal.shade100,
                    child: Text(
                      (d['full_name'] as String? ?? 'D')[0]
                          .toUpperCase(),
                      style: TextStyle(
                          color: Colors.teal.shade800,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(d['full_name'] ?? '',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    '${d['relationship_type']} | '
                    'Age: ${d['age'] ?? '-'} | '
                    '${isActive ? 'Active' : 'Inactive'}',
                  ),
                  trailing: linkId != null
                      ? IconButton(
                          icon: const Icon(Icons.delete,
                              color: Colors.red),
                          tooltip: 'Remove dependent',
                          onPressed: _loading
                              ? null
                              : () =>
                                  _deleteDependent(linkId),
                        )
                      : null,
                ),
              );
            }),

          const Divider(height: 32),

          // ── Add new dependent ─────────────────
          const Text(
            'Add New Dependent',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.indigo),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedRelationship,
            decoration: const InputDecoration(
              labelText: 'Relationship',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.family_restroom),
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
          TextField(
            controller: _depNameCtrl,
            decoration: const InputDecoration(
              labelText: 'Full Name *',
              border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _depDobCtrl,
            readOnly: true,
            onTap: _pickDepDob,
            decoration: const InputDecoration(
              labelText: 'Date of Birth',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.cake),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _depCcCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'CC Number (4 digits)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.credit_card),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _depMobileCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Mobile Number',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.phone),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _loading ? null : _addDependent,
            icon: const Icon(Icons.person_add),
            label: _loading
                ? const CircularProgressIndicator(
                    color: Colors.white)
                : const Text('Add Dependent',
                    style: TextStyle(fontSize: 16)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}