/// Episodes kept on this device for offline listening.
///
// Time-stamp: <Saturday 2026-12-26 10:00:00 +1100 Graham Williams>
///
/// Copyright (C) 2026, Togaware Pty Ltd
///
/// Licensed under the GNU General Public License, Version 3 (the "License").
///
/// License: https://opensource.org/license/gpl-3-0
//
// This program is free software: you can redistribute it and/or modify it under
// the terms of the GNU General Public License as published by the Free Software
// Foundation, either version 3 of the License, or (at your option) any later
// version.
//
// This program is distributed in the hope that it will be useful, but WITHOUT
// ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
// FOR A PARTICULAR PURPOSE. See the GNU General Public License for more
// details.
//
// You should have received a copy of the GNU General Public License along with
// this program. If not, see <https://opensource.org/license/gpl-3-0>.
///
/// Authors: Graham Williams

library;

import 'package:gap/gap.dart';
import 'package:markdown_tooltip/markdown_tooltip.dart';
import 'package:material_ui/material_ui.dart';

import 'package:radiopod/services/cast_downloads.dart';
import 'package:radiopod/widgets/app_snack_bar.dart';

/// How many episodes are kept offline and how much room they take, with a
/// button to delete them all. Left out where episodes cannot be kept.

class OfflineSection extends StatelessWidget {
  const OfflineSection({super.key});

  @override
  Widget build(BuildContext context) {
    if (!CastDownloads.supported) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;

    return ValueListenableBuilder<int>(
      valueListenable: CastDownloads.changes,
      builder: (context, _, _) {
        final (:count, :bytes) = CastDownloads.usage;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Gap(32),
            Text(
              'Offline episodes',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Gap(8),
            Text(
              count == 0
                  ? 'No episodes are kept on this device. The button under '
                        "an episode's information button keeps it here, to "
                        'play without a network.'
                  : '${count == 1 ? '1 episode is' : '$count episodes are'} '
                        'kept on this device, taking ${offlineSize(bytes)}. '
                        'Each is deleted once played.',
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
            const Gap(4),
            Text(
              'Episodes are downloaded from their publishers, as when they '
              'stream, and kept on this device only, never on your Pod.',
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
            if (count > 0) ...[
              const Gap(12),
              MarkdownTooltip(
                message: '''

                **Delete all**

                Delete every episode kept offline on this device, and stop
                any download under way. Your progress through them is kept,
                and they still play by streaming.

                ''',
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: const Text('Delete all'),
                  onPressed: () => _deleteAll(context, count),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _deleteAll(BuildContext context, int count) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete offline episodes?'),
        content: Text(
          'Delete ${count == 1 ? 'the episode' : 'all $count episodes'} '
          'kept on this device? They can be downloaded again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete all'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await CastDownloads.removeAll();
    if (context.mounted) {
      showPositiveSnackBar(context, 'Offline episodes deleted.');
    }
  }
}

/// [bytes] in megabytes, or gigabytes past a thousand.

String offlineSize(int bytes) {
  final mb = bytes / (1000 * 1000);
  if (mb >= 1000) return '${(mb / 1000).toStringAsFixed(1)} GB';

  return '${mb.toStringAsFixed(mb < 10 ? 1 : 0)} MB';
}
