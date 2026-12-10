import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const MaterialApp(home: ItemsPage()));

Future<List<dynamic>> fetchItems() async {
  // 10.0.2.2 = your PC, as seen from the Android emulator
  final res = await http.get(Uri.parse('http://10.0.2.2:8000/api/items/'));
  if (res.statusCode == 200) return jsonDecode(res.body) as List;
  throw Exception('Failed to load items');
}

class ItemsPage extends StatelessWidget {
  const ItemsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('EcoConnect')),
        body: FutureBuilder<List<dynamic>>(
          future: fetchItems(),
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) return Center(child: Text('${snap.error}'));
            final items = snap.data!;
            return ListView(
              children: items
                  .map((i) => ListTile(
                        title: Text(i['title']),
                        subtitle: Text(i['listing_type']),
                      ))
                  .toList(),
            );
          },
        ),
      );
}