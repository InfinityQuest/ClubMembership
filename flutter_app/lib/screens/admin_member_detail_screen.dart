import 'package:flutter/material.dart';
import 'admin_edit_member_screen.dart';

class AdminMemberDetailScreen extends StatelessWidget {
  final Map<String, dynamic> data;

  const AdminMemberDetailScreen({super.key, required this.data});

  // ... keep all existing _infoRow, _buildHeader,
  // _buildFacilityBadge, _buildMemberships,
  // _buildDependents methods exactly as before ...

  Color _statusColor(bool isActive) =>
      isActive ? Colors.green : Colors.red;

  Widget _infoRow(IconData icon, String label, String value) {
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
                style:
                    const TextStyle(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  IconData _facilityIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('gym')) return Icons.fitness_center;
    if (lower.contains('swim') || lower.contains('pool')) {
      return Icons.pool;
    }
    if (lower.contains('club')) return Icons.home;
    if (lower.contains('tennis')) return Icons.sports_tennis;
    return Icons.sports_handball;
  }

  Widget _buildHeader() {
    final isActive = data['is_active'] == true;
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.indigo.shade100,
                  child: Text(
                    (data['full_name'] as String? ?? 'M')[0]
                        .toUpperCase(),
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo.shade800,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['full_name'] ?? '',
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      Text(
                        data['is_employee'] == true
                            ? 'Employee'
                            : 'Member',
                        style: TextStyle(
                            color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color:
                        _statusColor(isActive).withOpacity(0.1),
                    border: Border.all(
                        color: _statusColor(isActive)),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                          isActive
                              ? Icons.check_circle
                              : Icons.cancel,
                          size: 16,
                          color: _statusColor(isActive)),
                      const SizedBox(width: 4),
                      Text(
                        isActive ? 'Active' : 'Inactive',
                        style: TextStyle(
                            color: _statusColor(isActive),
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _infoRow(Icons.badge, 'Employee Code',
                data['employee_code'] ?? '-'),
            _infoRow(Icons.credit_card, 'CC Number',
                data['cc_number'] ?? '-'),
            _infoRow(Icons.cake, 'Age',
                '${data['age'] ?? '-'} years'),
            _infoRow(Icons.phone, 'Mobile',
                data['mobile_no'] ?? '-'),
            _infoRow(Icons.email, 'Email',
                data['email'] ?? '-'),
          ],
        ),
      ),
    );
  }

  Widget _buildFacilityBadge(Map<String, dynamic> facility) {
    final isActive = facility['is_active'] == true;
    final isPaused = facility['is_paused'] == true;
    final name = facility['facility_name'] as String? ?? '';
    final validUpto = facility['valid_upto'] as String?;
    final validFrom = facility['valid_from'] as String?;

    Color badgeColor;
    String statusText;
    IconData statusIcon;

    if (!isActive) {
      badgeColor = Colors.red;
      statusText = 'Inactive';
      statusIcon = Icons.cancel;
    } else if (isPaused) {
      badgeColor = Colors.orange;
      statusText = 'Paused';
      statusIcon = Icons.pause_circle;
    } else {
      badgeColor = Colors.green;
      statusText = 'Active';
      statusIcon = Icons.check_circle;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.05),
        border: Border.all(color: badgeColor.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: badgeColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_facilityIcon(name),
                color: badgeColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Text(name,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        Icon(statusIcon,
                            size: 14, color: badgeColor),
                        const SizedBox(width: 4),
                        Text(statusText,
                            style: TextStyle(
                                color: badgeColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (validFrom != null)
                  Text('From: $validFrom',
                      style: const TextStyle(
                          fontSize: 12, color: Colors.grey)),
                if (validUpto != null)
                  Text('Valid upto: $validUpto',
                      style: TextStyle(
                          fontSize: 12,
                          color: badgeColor,
                          fontWeight: FontWeight.w500))
                else
                  Text('No expiry set',
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberships() {
    final memberships = data['memberships'] as List? ?? [];
    if (memberships.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.orange),
                SizedBox(width: 8),
                Text('No active memberships found'),
              ],
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text('Memberships',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 8),
        ...memberships.map<Widget>((m) {
          final facilities = m['facilities'] as List? ?? [];
          final mStatus = m['status'] as String? ?? '';
          return Card(
            margin: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 6),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Text(m['membership_type'] ?? '',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: mStatus == 'Active'
                              ? Colors.green.shade100
                              : Colors.orange.shade100,
                          borderRadius:
                              BorderRadius.circular(10),
                        ),
                        child: Text(mStatus,
                            style: TextStyle(
                                color: mStatus == 'Active'
                                    ? Colors.green.shade800
                                    : Colors.orange.shade800,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Start: ${m['start_date']}'),
                  Text(
                      'End: ${m['end_date'] ?? 'Open ended'}'),
                  if (facilities.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Text('Facility Access',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey)),
                    const SizedBox(height: 8),
                    ...facilities.map<Widget>((f) =>
                        _buildFacilityBadge(
                            f as Map<String, dynamic>)),
                  ] else
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('No facilities assigned',
                          style:
                              TextStyle(color: Colors.grey)),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDependents() {
    final dependents = data['dependents'] as List? ?? [];
    if (dependents.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text('Dependents',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 8),
        ...dependents.map<Widget>((d) {
          final depActive = d['is_active'] == true;
          return Card(
            margin: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.teal.shade100,
                child: Text(
                  (d['full_name'] as String? ?? 'D')[0]
                      .toUpperCase(),
                  style: TextStyle(
                      color: Colors.teal.shade800,
                      fontWeight: FontWeight.bold)),
              ),
              title: Text(d['full_name'] ?? '',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      '${d['relationship_type']} | Age: ${d['age'] ?? '-'}'),
                  if (d['cc_number'] != null)
                    Text('CC: ${d['cc_number']}',
                        style: const TextStyle(fontSize: 12)),
                ],
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: depActive
                      ? Colors.green.shade100
                      : Colors.red.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  depActive ? 'Active' : 'Inactive',
                  style: TextStyle(
                    color: depActive
                        ? Colors.green.shade800
                        : Colors.red.shade800,
                    fontSize: 11,
                  ),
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
    final memberships = data['memberships'] as List? ?? [];
    final allFacilities = <String, Map<String, dynamic>>{};
    for (final m in memberships) {
      final facilities = m['facilities'] as List? ?? [];
      for (final f in facilities) {
        final fMap = f as Map<String, dynamic>;
        final fname =
            (fMap['facility_name'] as String? ?? '').toLowerCase();
        allFacilities[fname] = fMap;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Member Details'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Member',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminEditMemberScreen(
                    personId: data['person_id'] as int,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 80),
        children: [
          _buildHeader(),
          const SizedBox(height: 8),
          if (allFacilities.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Quick Facility Summary',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 120,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16),
                children:
                    allFacilities.values.map<Widget>((f) {
                  final isActive = f['is_active'] == true;
                  final isPaused = f['is_paused'] == true;
                  final name =
                      f['facility_name'] as String? ?? '';
                  final validUpto =
                      f['valid_upto'] as String?;
                  Color cardColor;
                  String statusLabel;
                  if (!isActive) {
                    cardColor = Colors.red;
                    statusLabel = 'Inactive';
                  } else if (isPaused) {
                    cardColor = Colors.orange;
                    statusLabel = 'Paused';
                  } else {
                    cardColor = Colors.green;
                    statusLabel = 'Active';
                  }
                  return Container(
                    width: 150,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardColor.withOpacity(0.1),
                      border: Border.all(
                          color: cardColor.withOpacity(0.4)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Icon(_facilityIcon(name),
                            color: cardColor, size: 28),
                        const SizedBox(height: 6),
                        Text(name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        Text(statusLabel,
                            style: TextStyle(
                                color: cardColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                        if (validUpto != null)
                          Text('Till $validUpto',
                              style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],
          _buildMemberships(),
          const SizedBox(height: 16),
          _buildDependents(),
          const SizedBox(height: 16),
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