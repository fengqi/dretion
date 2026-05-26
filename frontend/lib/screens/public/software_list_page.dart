import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/software.dart';
import '../../router/router.dart';
import '../../services/api_service.dart';
import '../../widgets/filter_bar.dart';
import '../../widgets/software_card.dart';

class SoftwareListPage extends StatefulWidget {
  const SoftwareListPage({super.key});

  @override
  State<SoftwareListPage> createState() => _SoftwareListPageState();
}

class _SoftwareListPageState extends State<SoftwareListPage> {
  List<Software> _softwareList = [];
  bool _loading = true;
  String? _error;
  String _filter = 'all';
  late final ApiService _api;

  @override
  void initState() {
    super.initState();
    _api = apiService;
    _loadSoftware();
  }

  Future<void> _loadSoftware() async {
    setState(() => _loading = true);
    try {
      final filter = _filter == 'all' ? null : _filter;
      final list = await _api.getSoftwareList(filter: filter);
      setState(() {
        _softwareList = list;
        _error = null;
      });
    } on NetworkException catch (e) {
      setState(() => _error = e.message);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;

    return Scaffold(
      appBar: AppBar(
        title: const Text('dretion'),
        actions: [
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: '管理后台',
            onPressed: () => context.go('/admin'),
          ),
        ],
      ),
      body: SafeArea(
        child: _buildBody(isDesktop),
      ),
    );
  }

  Widget _buildBody(bool isDesktop) {
    final contentWidth = isDesktop ? 960.0 : double.infinity;

    if (_loading) {
      return _centeredContent(contentWidth, const Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return _centeredContent(contentWidth, _buildError());
    }
    if (_softwareList.isEmpty) {
      return _centeredContent(contentWidth, const Center(child: Text('暂无软件')));
    }

    return _centeredContent(
      contentWidth,
      Column(
        children: [
          FilterBar(
            currentFilter: _filter,
            onFilterChanged: (f) {
              setState(() => _filter = f);
              _loadSoftware();
            },
          ),
          Expanded(child: _buildGridOrList()),
        ],
      ),
    );
  }

  Widget _centeredContent(double maxWidth, Widget child) {
    if (maxWidth >= double.infinity) return child;
    return Center(
      child: SizedBox(width: maxWidth, child: child),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: _loadSoftware,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('重试'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridOrList() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;
        if (isWide) {
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _gridColumns(constraints.maxWidth),
              childAspectRatio: 2.5,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: _softwareList.length,
            itemBuilder: (context, index) => SoftwareCard(
              software: _softwareList[index],
              onTap: () => context.push('/software/${_softwareList[index].id}'),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: _loadSoftware,
          child: ListView.builder(
            itemCount: _softwareList.length,
            itemBuilder: (context, index) => SoftwareCard(
              software: _softwareList[index],
              onTap: () => context.push('/software/${_softwareList[index].id}'),
            ),
          ),
        );
      },
    );
  }

  int _gridColumns(double width) {
    if (width > 900) return 3;
    if (width > 700) return 2;
    return 1;
  }
}
