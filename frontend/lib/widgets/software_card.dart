import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/software.dart';
import 'version_badge.dart';

class SoftwareCard extends StatelessWidget {
  final Software software;
  final VoidCallback? onTap;

  const SoftwareCard({super.key, required this.software, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      software.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (software.website != null)
                    IconButton(
                      icon: const Icon(Icons.open_in_new, size: 18),
                      onPressed: () => launchUrl(Uri.parse(software.website!)),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      padding: EdgeInsets.zero,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              VersionBadge(software: software),
              if (software.lastCheckedAt != null) ...[
                const SizedBox(height: 4),
                Text(
                  '最后检查: ${_formatTimeAgo(software.lastCheckedAt!)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatTimeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    return '${diff.inDays}天前';
  }
}
