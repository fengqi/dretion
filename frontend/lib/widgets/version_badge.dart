import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../models/software.dart';

class VersionBadge extends StatelessWidget {
  final Software software;

  const VersionBadge({super.key, required this.software});

  @override
  Widget build(BuildContext context) {
    final color = _statusColor;
    final label = _statusLabel;
    final icon = _statusIcon;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            software.currentVersion ?? '-',
            style: TextStyle(fontWeight: FontWeight.w600, color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (software.latestVersion != null) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.arrow_forward, size: 14, color: Colors.grey),
          ),
          Flexible(
            child: Text(
              software.latestVersion!,
              style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            label,
            style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Color get _statusColor {
    if (software.isUntracked) return AppTheme.versionUntracked;
    if (software.isOutdated) return AppTheme.versionOutdated;
    return AppTheme.versionUpToDate;
  }

  String get _statusLabel {
    if (software.isUntracked) return '待确认';
    if (software.isOutdated) return '有更新';
    return '已最新';
  }

  IconData get _statusIcon {
    if (software.isUntracked) return Icons.help_outline;
    if (software.isOutdated) return Icons.error_outline;
    return Icons.check_circle_outline;
  }
}
