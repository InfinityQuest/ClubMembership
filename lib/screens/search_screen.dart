import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'member_home_screen.dart';
import 'scanner_screen.dart';

class SearchScreen extends StatefulWidget {
  final String token;
  const SearchScreen({super.key, required this.token});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final queryController = TextEditingController();
  List<dynamic> results = [];
  bool loading = false;
  String? error;

  Future<void> search() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final api = ApiService(widget.token);
      final data = await api.searchMember(queryController.text.trim());
      setState(() => results = data);
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Members'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ScannerScreen(token: widget.token),
                ),
              );
            },
            icon: const Icon(Icons.qr_code_scanner),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: queryController,
              decoration: const InputDecoration(
                labelText: 'Employee code / CC number / name',
              ),
              onSubmitted: (_) => search(),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loading ? null : search,
              child: Text(loading ? 'Searching...' : 'Search'),
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 16),
            Expanded(
              child: results.isEmpty
                  ? const Center(child: Text('No results'))
                  : ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (_, index) {
                        final item = results[index];
                        return Card(
                          child: ListTile(
                            title: Text(item['full_name'] ?? ''),
                            subtitle: Text(
                              'Emp: ${item['employee_code'] ?? '-'} | CC: ${item['cc_number'] ?? '-'}',
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MemberDetailScreen(
                                    token: widget.token,
                                    personId: item['id'],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}