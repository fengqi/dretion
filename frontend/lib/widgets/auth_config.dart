import 'package:flutter/material.dart';

class HeaderPair {
  final TextEditingController keyCtrl = TextEditingController();
  final TextEditingController valueCtrl = TextEditingController();
  HeaderPair(String key, String value) {
    keyCtrl.text = key;
    valueCtrl.text = value;
  }
  Map<String, String> toMap() => {'key': keyCtrl.text.trim(), 'value': valueCtrl.text.trim()};
  void dispose() { keyCtrl.dispose(); valueCtrl.dispose(); }
}

class AuthConfig {
  String type = 'none';
  final TextEditingController userCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  final TextEditingController tokenCtrl = TextEditingController();
  final List<HeaderPair> headers = [];

  void dispose() {
    userCtrl.dispose();
    passCtrl.dispose();
    tokenCtrl.dispose();
    for (final h in headers) h.dispose();
  }

  Map<String, dynamic> toJson() {
    switch (type) {
      case 'basic':
        return {'type': 'basic', 'username': userCtrl.text.trim(), 'password': passCtrl.text.trim()};
      case 'bearer':
        return {'type': 'bearer', 'token': tokenCtrl.text.trim()};
      case 'header':
        return {'type': 'header', 'headers': headers.map((h) => h.toMap()).where((m) => m['key']!.isNotEmpty).toList()};
      default:
        return {};
    }
  }

  void loadFrom(Map<String, dynamic>? auth) {
    if (auth == null) return;
    type = auth['type'] as String? ?? 'none';
    userCtrl.text = auth['username'] as String? ?? '';
    passCtrl.text = auth['password'] as String? ?? '';
    tokenCtrl.text = auth['token'] as String? ?? '';
    final hdrs = auth['headers'] as List<dynamic>?;
    if (hdrs != null) {
      headers.clear();
      for (final h in hdrs) {
        final m = h as Map<String, dynamic>;
        headers.add(HeaderPair(m['key'] as String? ?? '', m['value'] as String? ?? ''));
      }
    }
  }

  Widget build(BuildContext context, VoidCallback onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('认证方式', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'none', label: Text('无')),
            ButtonSegment(value: 'basic', label: Text('Basic')),
            ButtonSegment(value: 'bearer', label: Text('Bearer')),
            ButtonSegment(value: 'header', label: Text('Header')),
          ],
          selected: {type},
          onSelectionChanged: (v) { type = v.first; onChanged(); },
        ),
        const SizedBox(height: 12),
        if (type == 'basic') ...[
          TextField(controller: userCtrl, decoration: const InputDecoration(labelText: '用户名', border: OutlineInputBorder())),
          const SizedBox(height: 8),
          TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: '密码', border: OutlineInputBorder())),
        ],
        if (type == 'bearer')
          TextField(controller: tokenCtrl, decoration: const InputDecoration(labelText: 'Token', border: OutlineInputBorder(), hintText: 'Bearer token')),
        if (type == 'header') ...[
          ...headers.asMap().entries.map((entry) {
            final i = entry.key;
            final h = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(child: TextField(controller: h.keyCtrl, decoration: const InputDecoration(labelText: 'Header', border: OutlineInputBorder(), hintText: 'Key'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: h.valueCtrl, decoration: const InputDecoration(labelText: 'Value', border: OutlineInputBorder()))),
                  IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () { h.dispose(); headers.removeAt(i); onChanged(); }),
                ],
              ),
            );
          }),
          TextButton.icon(onPressed: () { headers.add(HeaderPair('', '')); onChanged(); }, icon: const Icon(Icons.add, size: 18), label: const Text('添加 Header')),
        ],
      ],
    );
  }
}
