import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';

class ManageAccountsScreen extends StatefulWidget {
  const ManageAccountsScreen({super.key});

  @override
  State<ManageAccountsScreen> createState() => _ManageAccountsScreenState();
}

class _ManageAccountsScreenState extends State<ManageAccountsScreen> {
  List<dynamic> users = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final api = ApiService();
      final token = await AuthService.instance.getToken();
      if (token != null) api.setToken(token);
      final response = await api.get('/users');
      final data = response['data'];
      if (data == null || data is! List) throw ApiException('Invalid users data');
      if (!mounted) return;
      setState(() {
        users = data;
        loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.message;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        error = 'Failed to load users.';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Accounts')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text(error!))
              : ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (_, i) {
                    final u = users[i] as Map<String, dynamic>;
                    return ListTile(
                      title: Text(u['name']?.toString() ?? ''),
                      subtitle: Text(u['email']?.toString() ?? ''),
                      trailing: Chip(label: Text(u['role']?.toString() ?? '')),
                    );
                  },
                ),
    );
  }
}
