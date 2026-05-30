import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  Future<String> _loadPrivacy() {
    return rootBundle.loadString(
      'assets/docs/privacy.md',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chính sách bảo mật'),
      ),
      body: FutureBuilder<String>(
        future: _loadPrivacy(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return Markdown(
            data: snapshot.data!,
            padding: const EdgeInsets.all(16),
          );
        },
      ),
    );
  }
}