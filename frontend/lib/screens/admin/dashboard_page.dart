import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/software.dart';
import '../../router/router.dart';
import '../../services/api_service.dart';
import '../../widgets/admin_layout.dart';
import '../../widgets/version_badge.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<Software> _softwareList = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSoftware();
  }

  Future<void> _loadSoftware() async {
    setState(() => _loading = true);
    try {
      final list = await apiService.adminGetSoftwareList();
      setState(() {
        _softwareList = list;
        _error = null;
      });
    } on NetworkException catch (e) {
      setState(() => _error = e.message);
    } on ApiException catch (e) {
      if (e.isAuthError) {
        context.go('/admin/login');
        return;
      }
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _deleteSoftware(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认删除'),
        content: const Text('删除后不可恢复'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('删除')),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await apiService.deleteSoftware(id);
      _loadSoftware();
    } on ApiException catch (e) {
      if (e.isAuthError) {
        context.go('/admin/login');
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('删除失败: ${e.message}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('删除失败: $e')),
      );
    }
  }

  Future<void> _checkSoftware(int id) async {
    try {
      await apiService.checkSoftware(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('检测完成')),
      );
      _loadSoftware();
    } on ApiException catch (e) {
      if (e.isAuthError) {
        context.go('/admin/login');
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('检测失败: ${e.message}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('检测失败: $e')),
      );
    }
  }

  Future<void> _checkAll() async {
    try {
      final results = await apiService.checkAll();
      if (!mounted) return;
      final updated = results.where((r) => r['checked'] == true).length;
      final errors = results.where((r) => r['error'] != null).length;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('检测完成: $updated 成功, $errors 失败')),
      );
      _loadSoftware();
    } on ApiException catch (e) {
      if (e.isAuthError) {
        context.go('/admin/login');
        return;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('检测失败: ${e.message}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('检测失败: $e')),
      );
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_token');
    apiService.clearToken();
    if (!mounted) return;
    context.go('/admin/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('管理后台'),
        leading: IconButton(
          icon: const Icon(Icons.home_outlined),
          tooltip: '返回主页',
          onPressed: () => context.go('/'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/admin/settings'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: AdminLayout(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('加载失败: $_error'),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: _loadSoftware,
              child: const Text('重试'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(child: Text('共 ${_softwareList.length} 个软件')),
              OutlinedButton.icon(
                onPressed: _checkAll,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('全部检测'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () async {
                  final result = await context.push<bool>('/admin/software/new');
                  if (result == true) _loadSoftware();
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('新增'),
              ),
            ],
          ),
        ),
        Expanded(child: _buildTable()),
      ],
    );
  }

  Widget _buildTable() {
    return ListView.builder(
      itemCount: _softwareList.length,
      itemBuilder: (context, index) {
        final s = _softwareList[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            title: Text(s.name),
            subtitle: VersionBadge(software: s),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.refresh, size: 20),
                  tooltip: '单独检测',
                  onPressed: () => _checkSoftware(s.id),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: () async {
                    final result = await context.push<bool>('/admin/software/${s.id}/edit');
                    if (result == true) _loadSoftware();
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                  onPressed: () => _deleteSoftware(s.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
