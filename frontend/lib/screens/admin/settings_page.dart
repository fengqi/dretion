import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../router/router.dart';
import '../../services/api_service.dart';
import '../../widgets/admin_layout.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _tokenCtrl = TextEditingController();
  final _apiUrlCtrl = TextEditingController();
  final _tidyServerCtrl = TextEditingController();
  final _tidyTopicCtrl = TextEditingController();
  final _gotifyServerCtrl = TextEditingController();
  final _gotifyTokenCtrl = TextEditingController();
  final _smtpHostCtrl = TextEditingController();
  final _smtpPortCtrl = TextEditingController();
  final _smtpUserCtrl = TextEditingController();
  final _smtpPassCtrl = TextEditingController();
  final _smtpFromCtrl = TextEditingController();
  final _smtpToCtrl = TextEditingController();

  int _checkInterval = 360;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _tokenCtrl.dispose();
    _apiUrlCtrl.dispose();
    _tidyServerCtrl.dispose();
    _tidyTopicCtrl.dispose();
    _gotifyServerCtrl.dispose();
    _gotifyTokenCtrl.dispose();
    _smtpHostCtrl.dispose();
    _smtpPortCtrl.dispose();
    _smtpUserCtrl.dispose();
    _smtpPassCtrl.dispose();
    _smtpFromCtrl.dispose();
    _smtpToCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _apiUrlCtrl.text = prefs.getString('base_url') ?? 'http://localhost:8080';

      final settings = await apiService.getSettings();
      _checkInterval = settings.checkIntervalMinutes;

      final ntfy = settings.notifyConfig['ntfy'] as Map<String, dynamic>?;
      _tidyServerCtrl.text = ntfy?['server'] as String? ?? '';
      _tidyTopicCtrl.text = ntfy?['topic'] as String? ?? '';

      final gotify = settings.notifyConfig['gotify'] as Map<String, dynamic>?;
      _gotifyServerCtrl.text = gotify?['server'] as String? ?? '';
      _gotifyTokenCtrl.text = gotify?['token'] as String? ?? '';

      final email = settings.notifyConfig['email'] as Map<String, dynamic>?;
      _smtpHostCtrl.text = email?['smtp_host'] as String? ?? '';
      _smtpPortCtrl.text = email?['smtp_port']?.toString() ?? '587';
      _smtpUserCtrl.text = email?['username'] as String? ?? '';
      _smtpPassCtrl.text = email?['password'] as String? ?? '';
      _smtpFromCtrl.text = email?['from'] as String? ?? '';
      _smtpToCtrl.text = email?['to'] as String? ?? '';
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('加载设置失败: ${e.message}')),
      );
    } on NetworkException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('加载设置失败: ${e.message}')),
      );
    } catch (_) {
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    setState(() => _loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final newUrl = _apiUrlCtrl.text.trim();
      if (newUrl.isNotEmpty) {
        await prefs.setString('base_url', newUrl);
      }

      await apiService.updateSettings({
        'github_token': _tokenCtrl.text.trim().isEmpty ? null : _tokenCtrl.text.trim(),
        'check_interval_minutes': _checkInterval,
        'notify_config': {
          'ntfy': {
            'server': _tidyServerCtrl.text.trim(),
            'topic': _tidyTopicCtrl.text.trim(),
          },
          'gotify': {
            'server': _gotifyServerCtrl.text.trim(),
            'token': _gotifyTokenCtrl.text.trim(),
          },
          'email': {
            'smtp_host': _smtpHostCtrl.text.trim(),
            'smtp_port': int.tryParse(_smtpPortCtrl.text.trim()) ?? 587,
            'username': _smtpUserCtrl.text.trim(),
            'password': _smtpPassCtrl.text.trim(),
            'from': _smtpFromCtrl.text.trim(),
            'to': _smtpToCtrl.text.trim(),
          },
        },
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('设置已保存')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('保存失败: ${e.message}')),
      );
    } on NetworkException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('保存失败: ${e.message}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('保存失败: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: AdminLayout(
        child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('服务器地址',
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _apiUrlCtrl,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'http://localhost:8080',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '修改后需要重启应用才能生效',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('GitHub Token',
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _tokenCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'ghp_xxxxxxxxxxxx',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('检测间隔',
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          initialValue: _checkInterval,
                          decoration:
                              const InputDecoration(border: OutlineInputBorder()),
                          items: const [
                            DropdownMenuItem(value: 60, child: Text('1 小时')),
                            DropdownMenuItem(value: 180, child: Text('3 小时')),
                            DropdownMenuItem(value: 360, child: Text('6 小时')),
                            DropdownMenuItem(value: 720, child: Text('12 小时')),
                            DropdownMenuItem(value: 1440, child: Text('24 小时')),
                          ],
                          onChanged: (v) =>
                              setState(() => _checkInterval = v!),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('通知渠道',
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 16),
                        _sectionTitle('ntfy'),
                        TextField(
                          controller: _tidyServerCtrl,
                          decoration: const InputDecoration(
                            labelText: '服务器地址',
                            border: OutlineInputBorder(),
                            hintText: 'https://ntfy.sh',
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _tidyTopicCtrl,
                          decoration: const InputDecoration(
                            labelText: '主题',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _sectionTitle('Gotify'),
                        TextField(
                          controller: _gotifyServerCtrl,
                          decoration: const InputDecoration(
                            labelText: '服务器地址',
                            border: OutlineInputBorder(),
                            hintText: 'https://gotify.example.com',
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _gotifyTokenCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Token',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _sectionTitle('Email (SMTP)'),
                        TextField(
                          controller: _smtpHostCtrl,
                          decoration: const InputDecoration(
                            labelText: 'SMTP 服务器',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _smtpPortCtrl,
                          decoration: const InputDecoration(
                            labelText: '端口',
                            border: OutlineInputBorder(),
                            hintText: '587',
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _smtpUserCtrl,
                          decoration: const InputDecoration(
                            labelText: '用户名',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _smtpPassCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: '密码',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _smtpFromCtrl,
                          decoration: const InputDecoration(
                            labelText: '发件人地址',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _smtpToCtrl,
                          decoration: const InputDecoration(
                            labelText: '收件人地址',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _loading ? null : _save,
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator(strokeWidth: 2))
                        : const Text('保存'),
                  ),
                ),
              ],
            ),
    ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title,
          style:
              const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
    );
  }
}
