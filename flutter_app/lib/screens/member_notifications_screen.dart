import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_client.dart';
import '../services/member_service.dart';

class MemberNotificationsScreen extends StatefulWidget {
  const MemberNotificationsScreen({super.key});

  @override
  State<MemberNotificationsScreen> createState() =>
      _MemberNotificationsScreenState();
}

class _MemberNotificationsScreenState
    extends State<MemberNotificationsScreen> {
  List<dynamic> _notifications = [];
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
      final service = MemberService(client);
      final res = await service.getMyNotifications();
      setState(() => _notifications = res);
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
        title: const Text('My Notifications'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _load,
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
                          style: const TextStyle(
                              color: Colors.red)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                          onPressed: _load,
                          child: const Text('Retry')),
                    ],
                  ),
                )
              : _notifications.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_off,
                              size: 64,
                              color: Colors.grey),
                          SizedBox(height: 12),
                          Text('No notifications yet',
                              style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _notifications.length,
                      itemBuilder: (ctx, idx) {
                        final n = _notifications[idx]
                            as Map<String, dynamic>;
                        final isBroadcast =
                            n['is_broadcast'] == true;
                        return Card(
                          margin: const EdgeInsets.only(
                              bottom: 10),
                          child: Padding(
                            padding:
                                const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor:
                                          isBroadcast
                                              ? Colors.amber
                                                  .shade100
                                              : Colors.indigo
                                                  .shade100,
                                      child: Icon(
                                        isBroadcast
                                            ? Icons.campaign
                                            : Icons.person,
                                        size: 18,
                                        color: isBroadcast
                                            ? Colors.amber
                                                .shade800
                                            : Colors.indigo
                                                .shade800,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        n['title'] ?? '',
                                        style:
                                            const TextStyle(
                                          fontSize: 16,
                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding:
                                          const EdgeInsets
                                              .symmetric(
                                              horizontal: 8,
                                              vertical: 2),
                                      decoration:
                                          BoxDecoration(
                                        color: isBroadcast
                                            ? Colors.amber
                                                .shade50
                                            : Colors.indigo
                                                .shade50,
                                        borderRadius:
                                            BorderRadius
                                                .circular(8),
                                      ),
                                      child: Text(
                                        isBroadcast
                                            ? 'Broadcast'
                                            : 'Personal',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: isBroadcast
                                              ? Colors.amber
                                                  .shade800
                                              : Colors.indigo
                                                  .shade800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (n['message'] != null) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    n['message'] as String,
                                    style: const TextStyle(
                                        fontSize: 14),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Text(
                                  n['created_at']
                                          ?.toString()
                                          .substring(0, 16) ??
                                      '',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color:
                                        Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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