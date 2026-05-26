import 'dart:convert';

import 'package:flutter/material.dart';

import '../../router/router.dart';
import '../../widgets/auth_config.dart';

class SoftwareFormPage extends StatefulWidget {
  final int? editId;

  const SoftwareFormPage({super.key, this.editId});

  @override
  State<SoftwareFormPage> createState() => _SoftwareFormPageState();
}

class _SoftwareFormPageState extends State<SoftwareFormPage> {
  final _nameCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  final _repoCtrl = TextEditingController();
  final _apiUrlCtrl = TextEditingController();
  final _expressionCtrl = TextEditingController();
  final _selectorCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  final _currentVersionCtrl = TextEditingController();
  final _cvApiUrlCtrl = TextEditingController();
  final _cvExpressionCtrl = TextEditingController();
  final _cvSelectorCtrl = TextEditingController();
  final _cvBodyCtrl = TextEditingController();
  final AuthConfig _lvAuth = AuthConfig();
  final AuthConfig _cvAuth = AuthConfig();

  String _checkType = 'github_release';
  String _method = 'GET';
  String _currentVersionType = 'manual';
  String _cvMethod = 'GET';
  List<String> _notifyChannels = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.editId != null) {
      _loadSoftware();
    }
  }

  Future<void> _loadSoftware() async {
    try {
      final data = await apiService.getSoftwareDetail(widget.editId!);
      setState(() {
        _nameCtrl.text = data['name'] as String? ?? '';
        _websiteCtrl.text = data['website'] as String? ?? '';
        _checkType = data['check_type'] as String? ?? 'github_release';
        _currentVersionType = data['current_version_type'] as String? ?? 'manual';
        _currentVersionCtrl.text = data['current_version'] as String? ?? '';

        final channelsStr = data['notify_channels'] as String?;
        if (channelsStr != null) {
          _notifyChannels = (jsonDecode(channelsStr) as List<dynamic>).cast<String>();
        }

        final cvConfigJson = data['current_version_config'] as String?;
        if (cvConfigJson != null) {
          final cvConfig = jsonDecode(cvConfigJson) as Map<String, dynamic>;
          _cvApiUrlCtrl.text = cvConfig['url'] as String? ?? '';
          _cvExpressionCtrl.text = cvConfig['expression'] as String? ?? '';
          _cvSelectorCtrl.text = cvConfig['selector'] as String? ?? '';
          _cvBodyCtrl.text = cvConfig['body'] as String? ?? '';
          _cvMethod = cvConfig['method'] as String? ?? 'GET';
          _cvAuth.loadFrom(cvConfig['auth'] as Map<String, dynamic>?);
        }

        final configJson = data['check_config'] as String?;
        if (configJson != null) {
          final config = jsonDecode(configJson) as Map<String, dynamic>;
          _repoCtrl.text = config['repo'] as String? ?? '';
          _apiUrlCtrl.text = config['url'] as String? ?? '';
          _expressionCtrl.text = config['expression'] as String? ?? '';
          _selectorCtrl.text = config['selector'] as String? ?? '';
          _bodyCtrl.text = config['body'] as String? ?? '';
          _method = config['method'] as String? ?? 'GET';
          _lvAuth.loadFrom(config['auth'] as Map<String, dynamic>?);
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _websiteCtrl.dispose();
    _repoCtrl.dispose();
    _apiUrlCtrl.dispose();
    _expressionCtrl.dispose();
    _selectorCtrl.dispose();
    _bodyCtrl.dispose();
    _currentVersionCtrl.dispose();
    _cvApiUrlCtrl.dispose();
    _cvExpressionCtrl.dispose();
    _cvSelectorCtrl.dispose();
    _cvBodyCtrl.dispose();
    _lvAuth.dispose();
    _cvAuth.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildCheckConfig() {
    final authJson = _lvAuth.toJson();

    switch (_checkType) {
      case 'github_release':
        return {
          'repo': _repoCtrl.text.trim(),
          'expression': _expressionCtrl.text.trim().isNotEmpty
              ? _expressionCtrl.text.trim()
              : '.tag_name',
        };
      case 'api':
        return {
          'url': _apiUrlCtrl.text.trim(),
          'expression': _expressionCtrl.text.trim(),
          'method': _method,
          if (_method != 'GET' && _bodyCtrl.text.trim().isNotEmpty)
            'body': _bodyCtrl.text.trim(),
          if (authJson.isNotEmpty) 'auth': authJson,
        };
      case 'html_scrape':
        return {
          'url': _apiUrlCtrl.text.trim(),
          'selector': _selectorCtrl.text.trim(),
          'method': _method,
          if (_method != 'GET' && _bodyCtrl.text.trim().isNotEmpty)
            'body': _bodyCtrl.text.trim(),
          if (authJson.isNotEmpty) 'auth': authJson,
        };
      default:
        return {};
    }
  }

  Map<String, dynamic> _buildCurrentVersionConfig() {
    final authJson = _cvAuth.toJson();
    switch (_currentVersionType) {
      case 'api':
        return {
          'url': _cvApiUrlCtrl.text.trim(),
          'expression': _cvExpressionCtrl.text.trim(),
          'method': _cvMethod,
          if (_cvMethod != 'GET' && _cvBodyCtrl.text.trim().isNotEmpty)
            'body': _cvBodyCtrl.text.trim(),
          if (authJson.isNotEmpty) 'auth': authJson,
        };
      case 'html_scrape':
        return {
          'url': _cvApiUrlCtrl.text.trim(),
          'selector': _cvSelectorCtrl.text.trim(),
          'method': _cvMethod,
          if (_cvMethod != 'GET' && _cvBodyCtrl.text.trim().isNotEmpty)
            'body': _cvBodyCtrl.text.trim(),
          if (authJson.isNotEmpty) 'auth': authJson,
        };
      default:
        return {};
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入软件名称')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final data = <String, dynamic>{
        'name': _nameCtrl.text.trim(),
        'website': _websiteCtrl.text.trim().isEmpty ? null : _websiteCtrl.text.trim(),
        'check_type': _checkType,
        'check_config': _buildCheckConfig(),
        'current_version_type': _currentVersionType == 'manual' ? 'manual' : _currentVersionType,
        'current_version': _currentVersionCtrl.text.trim().isEmpty ? null : _currentVersionCtrl.text.trim(),
        'current_version_config': _currentVersionType == 'manual' ? null : _buildCurrentVersionConfig(),
        'notify_channels': _notifyChannels,
      };

      if (widget.editId != null) {
        await apiService.updateSoftware(widget.editId!, data);
      } else {
        await apiService.createSoftware(data);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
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
    final isEdit = widget.editId != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? '编辑软件' : '新增软件')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: '名称 *', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _websiteCtrl,
                decoration: const InputDecoration(
                  labelText: '官网',
                  border: OutlineInputBorder(),
                  hintText: 'https://github.com/owner/repo 自动识别',
                ),
                onChanged: (v) {
                  final match = RegExp(r'github\.com[/:]([^/\s]+/[^/\s]+)').firstMatch(v);
                  if (match != null) {
                    setState(() {
                      _checkType = 'github_release';
                      _repoCtrl.text = match.group(1)!;
                    });
                  }
                },
              ),
              const SizedBox(height: 24),
              Text('最新版本检测方式', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              _buildCheckTypeSelector(),
              const SizedBox(height: 16),
              ..._buildConfigFields(),
              const SizedBox(height: 24),
              Text('当前部署版本', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'manual', label: Text('手动填写')),
                  ButtonSegment(value: 'api', label: Text('API 获取')),
                  ButtonSegment(value: 'html_scrape', label: Text('HTML 抓取')),
                ],
                selected: {_currentVersionType},
                onSelectionChanged: (v) => setState(() => _currentVersionType = v.first),
              ),
              if (_currentVersionType == 'manual') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _currentVersionCtrl,
                  decoration: const InputDecoration(
                    labelText: '当前版本号',
                    border: OutlineInputBorder(),
                    hintText: '例如: 1.24.0',
                  ),
                ),
              ] else ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _cvApiUrlCtrl,
                  decoration: InputDecoration(
                    labelText: _currentVersionType == 'api' ? 'API URL' : '页面 URL',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                _buildMethodSelector(forCurrentVersion: true),
                const SizedBox(height: 12),
                if (_cvMethod != 'GET')
                  TextField(
                    controller: _cvBodyCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: '请求体 (Request Body)',
                      border: OutlineInputBorder(),
                      hintText: '{"key": "value"}',
                    ),
                  ),
                if (_cvMethod != 'GET') const SizedBox(height: 12),
                if (_currentVersionType == 'api')
                  TextField(
                    controller: _cvExpressionCtrl,
                    decoration: const InputDecoration(
                      labelText: '提取表达式 (JSONPath)',
                      border: OutlineInputBorder(),
                      hintText: '.version',
                    ),
                  )
                else
                  TextField(
                    controller: _cvSelectorCtrl,
                    decoration: const InputDecoration(
                      labelText: 'CSS 选择器',
                      border: OutlineInputBorder(),
                  ),
                ),
                if (_currentVersionType != 'manual') ...[
                  const SizedBox(height: 16),
                  _cvAuth.build(context, () => setState(() {})),
                ],
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: 320,
                child: FilledButton(
                  onPressed: _loading ? null : _save,
                  child: _loading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(isEdit ? '保存修改' : '创建'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckTypeSelector() {
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'github_release', label: Text('GitHub Release'), icon: Icon(Icons.code, size: 18)),
        ButtonSegment(value: 'api', label: Text('HTTP API'), icon: Icon(Icons.api, size: 18)),
        ButtonSegment(value: 'html_scrape', label: Text('HTML 抓取'), icon: Icon(Icons.web, size: 18)),
      ],
      selected: {_checkType},
      onSelectionChanged: (v) => setState(() => _checkType = v.first),
    );
  }

  Widget _buildMethodSelector({bool forCurrentVersion = false}) {
    final method = forCurrentVersion ? _cvMethod : _method;
    return DropdownButtonFormField<String>(
      value: method,
      decoration: const InputDecoration(
        labelText: '请求方式',
        border: OutlineInputBorder(),
      ),
      items: const [
        DropdownMenuItem(value: 'GET', child: Text('GET')),
        DropdownMenuItem(value: 'POST', child: Text('POST')),
        DropdownMenuItem(value: 'PUT', child: Text('PUT')),
        DropdownMenuItem(value: 'PATCH', child: Text('PATCH')),
        DropdownMenuItem(value: 'DELETE', child: Text('DELETE')),
        DropdownMenuItem(value: 'HEAD', child: Text('HEAD')),
      ],
      onChanged: (v) {
        setState(() {
          if (forCurrentVersion) {
            _cvMethod = v ?? 'GET';
          } else {
            _method = v ?? 'GET';
          }
        });
      },
    );
  }

  List<Widget> _buildConfigFields() {
    switch (_checkType) {
      case 'github_release':
        return [
          TextField(
            controller: _repoCtrl,
            decoration: const InputDecoration(
              labelText: '仓库地址 (owner/repo)',
              border: OutlineInputBorder(),
              hintText: 'nginx/nginx',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _expressionCtrl,
            decoration: const InputDecoration(
              labelText: '提取表达式 (可选，默认 .tag_name)',
              border: OutlineInputBorder(),
              hintText: '.tag_name',
            ),
          ),
        ];
      case 'api':
        return [
          TextField(
            controller: _apiUrlCtrl,
            decoration: const InputDecoration(
              labelText: 'API URL',
              border: OutlineInputBorder(),
              hintText: 'https://api.example.com/version',
            ),
          ),
          const SizedBox(height: 12),
          _buildMethodSelector(),
          const SizedBox(height: 12),
          if (_method != 'GET')
            TextField(
              controller: _bodyCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: '请求体 (Request Body)',
                border: OutlineInputBorder(),
                hintText: '{"key": "value"}',
              ),
            ),
          if (_method != 'GET') const SizedBox(height: 12),
          TextField(
            controller: _expressionCtrl,
            decoration: const InputDecoration(
              labelText: '提取表达式 (JSONPath)',
              border: OutlineInputBorder(),
              hintText: '.version 或 .data.latest_version',
            ),
          ),
          const SizedBox(height: 12),
          _lvAuth.build(context, () => setState(() {})),
        ];
      case 'html_scrape':
        return [
          TextField(
            controller: _apiUrlCtrl,
            decoration: const InputDecoration(
              labelText: '页面 URL',
              border: OutlineInputBorder(),
              hintText: 'https://nginx.org/en/download.html',
            ),
          ),
          const SizedBox(height: 12),
          _buildMethodSelector(),
          const SizedBox(height: 12),
          if (_method != 'GET')
            TextField(
              controller: _bodyCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: '请求体 (Request Body)',
                border: OutlineInputBorder(),
                hintText: '{"key": "value"}',
              ),
            ),
          if (_method != 'GET') const SizedBox(height: 12),
          TextField(
            controller: _selectorCtrl,
            decoration: const InputDecoration(
              labelText: 'CSS 选择器',
              border: OutlineInputBorder(),
              hintText: '.version > a',
            ),
          ),
          const SizedBox(height: 12),
          _lvAuth.build(context, () => setState(() {})),
        ];
      default:
        return [];
    }
  }
}
