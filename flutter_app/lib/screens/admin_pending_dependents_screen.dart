import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_client.dart';

class AdminPendingDependentsScreen extends StatefulWidget {
  const AdminPendingDependentsScreen({super.key});

  @override
  State<AdminPendingDependentsScreen> createState() =>
      _AdminPendingDependentsScreenState();
}

class _AdminPendingDependentsScreenState
    extends State<AdminPendingDependentsScreen> {
  List<dynamic> _requests = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = context.read<ApiClient>();
      final res = await client
          .getList('/members/pending-dependents');
      setState(() => _requests = res);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _approve(int requestId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Approve Dependent'),
        content: const Text(
            'Are you sure you want to approve this dependent request? '
            'The dependent will be added to the member profile.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final client = context.read<ApiClient>();
      await client.postJson(
        '/members/pending-dependents/$requestId/approve',
        body: {},
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Dependent approved and added to member'),
            backgroundColor: Colors.green,
          ),
        );
      }
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _reject(int requestId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Request'),
        content: const Text(
            'Are you sure you want to reject this dependent request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.red),
              foregroundColor: Colors.red,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final client = context.read<ApiClient>();
      await client.postJson(
        '/members/pending-dependents/$requestId/reject',
        body: {},
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request rejected'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _infoRow(
      IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.grey),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: const TextStyle(
                color: Colors.grey, fontSize: 12),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(
      Map<String, dynamic> r) {
    final requestId = r['id'] as int?;
    final status = r['status'] as String? ?? 'Pending';

    Color statusColor;
    switch (status) {
      case 'Approved':
        statusColor = Colors.green;
        break;
      case 'Rejected':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.orange;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ────────────────────────────
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor:
                      Colors.deepPurple.shade100,
                  child: Text(
                    (r['full_name'] as String? ??
                            'D')[0]
                        .toUpperCase(),
                    style: TextStyle(
                      color: Colors.deepPurple.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        r['full_name'] ?? '',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        r['relationship_type'] ?? '',
                        style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color:
                        statusColor.withOpacity(0.1),
                    border: Border.all(
                        color: statusColor),
                    borderRadius:
                        BorderRadius.circular(10),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 18),

            // ── Details ───────────────────────────
            _infoRow(Icons.person, 'Member ID',
                '${r['member_person_id'] ?? '-'}'),
            if (r['date_of_birth'] != null)
              _infoRow(Icons.cake, 'Date of Birth',
                  r['date_of_birth'].toString()),
            if (r['cc_number'] != null)
              _infoRow(Icons.credit_card, 'CC Number',
                  r['cc_number'].toString()),
            if (r['mobile_no'] != null)
              _infoRow(Icons.phone, 'Mobile',
                  r['mobile_no'].toString()),
            _infoRow(
              Icons.access_time,
              'Requested on',
              r['created_at']
                      ?.toString()
                      .substring(0, 16) ??
                  '-',
            ),

            // ── Action buttons (only for Pending) ─
            if (status == 'Pending' &&
                requestId != null) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check,
                          size: 16),
                      label: const Text('Approve'),
                      onPressed: () =>
                          _approve(requestId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding:
                            const EdgeInsets.symmetric(
                                vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.close,
                          size: 16, color: Colors.red),
                      label: const Text(
                        'Reject',
                        style: TextStyle(
                            color: Colors.red),
                      ),
                      onPressed: () =>
                          _reject(requestId),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                            color: Colors.red),
                        padding:
                            const EdgeInsets.symmetric(
                                vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            // ── Already reviewed ──────────────────
            if (status != 'Pending' &&
                r['reviewed_at'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Reviewed on: ${r['reviewed_at'].toString().substring(0, 16)}',
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _requests
        .where((r) =>
            (r as Map<String, dynamic>)['status'] ==
            'Pending')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dependent Requests'),
            if (!_loading && pendingCount > 0)
              Text(
                '$pendingCount pending',
                style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70),
              ),
          ],
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator())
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
                          onPressed: _load,
                          child: const Text('Retry')),
                    ],
                  ),
                )
              : _requests.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle,
                              size: 64,
                              color: Colors.green),
                          SizedBox(height: 12),
                          Text(
                            'No pending requests',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _requests.length,
                      itemBuilder: (ctx, idx) {
                        final r = _requests[idx]
                            as Map<String, dynamic>;
                        return _buildRequestCard(r);
                      },
                    ),
      bottomNavigationBar: const Padding(
        padding: EdgeInsets.all(8),
        child: Text(
          'Developed by Niraj Kumar Choudhary',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 11, color: Colors.grey),
        ),
      ),
    );
  }
}