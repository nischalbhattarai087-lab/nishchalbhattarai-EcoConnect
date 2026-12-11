import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();
  Map<String, dynamic>? _user;
  late Future<List<dynamic>> _itemsFuture;

  @override
  void initState() {
    super.initState();
    _itemsFuture = _fetchItems();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await _authService.getMe();
    if (mounted) setState(() => _user = user);
  }

  Future<List<dynamic>> _fetchItems() async {
    final token = await _authService.getAccessToken();
    final response = await http.get(
      Uri.parse('${AppConfig.apiBaseUrl}/items/'),
      headers: token == null ? null : {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return decoded is List ? decoded : <dynamic>[];
    }
    throw Exception('Failed to load items');
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _user?['first_name']?.toString();
    final title = displayName != null && displayName.isNotEmpty
        ? 'Welcome, $displayName'
        : 'EcoConnect';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _itemsFuture = _fetchItems());
          await _itemsFuture;
        },
        child: FutureBuilder<List<dynamic>>(
          future: _itemsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ListView(
                children: [
                  SizedBox(
                    height: 300,
                    child: Center(child: Text('${snapshot.error}')),
                  ),
                ],
              );
            }

            final items = snapshot.data ?? <dynamic>[];
            if (items.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(
                    height: 300,
                    child: Center(child: Text('No listings yet')),
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = items[index] as Map<String, dynamic>;
                final price = item['price']?.toString();
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        (item['listing_type']?.toString() ?? '?')
                            .substring(0, 1)
                            .toUpperCase(),
                      ),
                    ),
                    title: Text(item['title']?.toString() ?? 'Untitled'),
                    subtitle: Text(
                      item['description']?.toString().isNotEmpty == true
                          ? item['description'].toString()
                          : item['listing_type']?.toString() ?? '',
                    ),
                    trailing: price != null && price.isNotEmpty
                        ? Text(price)
                        : null,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
