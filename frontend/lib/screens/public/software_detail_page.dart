import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/software.dart';
import '../../models/version_history.dart';
import '../../router/router.dart';
import '../../services/api_service.dart';
import '../../widgets/version_badge.dart';

class SoftwareDetailPage extends StatefulWidget {
  final int id;

  const SoftwareDetailPage({super.key, required this.id});

  @override
  State<SoftwareDetailPage> createState() => _SoftwareDetailPageState();
}

class _SoftwareDetailPageState extends State<SoftwareDetailPage> {
  Software? _software;
  List<VersionHistoryEntry> _history = [];
  String? _checkConfig;
  bool _loading = true;
  late final ApiService _api;

  @override
  void initState() {
    super.initState();
    _api = apiService;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    try {
      final data = await _api.getSoftwareDetail(widget.id);
      final historyList = (data['history'] as List<dynamic>?) ?? [];
      setState(() {
        _software = Software.fromJson(data);
        _history = historyList
            .map((e) => VersionHistoryEntry.fromJson(e as Map<String, dynamic>))
            .toList();
        _checkConfig = data['check_config'] as String?;
      });
    } catch (_) {
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_software?.name ?? '软件详情'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _software == null
              ? const Center(child: Text('软件不存在'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            VersionBadge(software: _software!),
                            const SizedBox(height: 12),
                            if (_software!.website != null)
                              InkWell(
                                onTap: () => launchUrl(Uri.parse(_software!.website!)),
                                child: Text(
                                  _software!.website!,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                              ),
                            if (_software!.lastCheckedAt != null) ...[
                              const SizedBox(height: 8),
                              Text('最后检查: ${_software!.lastCheckedAt}'),
                            ],
                            if (_checkConfig != null) ...[
                              const SizedBox(height: 8),
                              Text('检测方式: ${_software!.checkType}'),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('版本变更历史', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (_history.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('暂无变更记录', style: TextStyle(color: Colors.grey)),
                        ),
                      )
                    else
                      ...List.generate(_history.length, (i) {
                        final h = _history[i];
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.tag),
                            title: Text(h.version),
                            subtitle: Text(h.detectedAt.toIso8601String()),
                            trailing: h.source != null ? Text(h.source!, style: const TextStyle(fontSize: 12)) : null,
                          ),
                        );
                      }),
                  ],
                ),
    );
  }
}
