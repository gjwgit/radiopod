/// PodcastScreen — a podcast's casts, to read about, play, or skip.
///
// Time-stamp: <Friday 2026-10-16 06:00:00 +1100 Graham Williams>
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
import 'package:provider/provider.dart';

import 'package:radiopod/models/cast.dart';
import 'package:radiopod/models/station.dart';
import 'package:radiopod/screens/podcast_widgets/cast_notes_dialog.dart';
import 'package:radiopod/screens/podcast_widgets/cast_tile.dart';
import 'package:radiopod/screens/podcast_widgets/episode_filter.dart';
import 'package:radiopod/screens/podcast_widgets/podcast_description.dart';
import 'package:radiopod/screens/podcast_widgets/swipe_to_skip.dart';
import 'package:radiopod/screens/stations_widgets/station_properties_dialog.dart';
import 'package:radiopod/services/app_provider.dart';
import 'package:radiopod/services/cast_downloads.dart';
import 'package:radiopod/services/player.dart';
import 'package:radiopod/utils/station_filter.dart';
import 'package:radiopod/widgets/app_snack_bar.dart';
import 'package:radiopod/widgets/cast_controls.dart';
import 'package:radiopod/widgets/error_dialog.dart';
import 'package:radiopod/widgets/now_playing.dart';
import 'package:radiopod/widgets/station_tile.dart';

/// Every cast of one podcast, newest first.
///
/// 20261016 gjw Reached from the Casts action on a podcast's row in
/// Stations. The row itself stays the quick way in — a tap plays the
/// latest cast still to hear — and this page is for choosing: reading the
/// show notes, playing an older cast, or skipping the ones not wanted
/// so the podcast skips them.
///
/// 20261025 gjw The filter starts with [initialFilter], the Stations
/// filter's text, so a podcast found there by an episode's topic opens on
/// the episodes that matched.

class PodcastScreen extends StatefulWidget {
  final String podcastId;
  final String initialFilter;

  const PodcastScreen({
    super.key,
    required this.podcastId,
    this.initialFilter = '',
  });

  @override
  State<PodcastScreen> createState() => _PodcastScreenState();
}

class _PodcastScreenState extends State<PodcastScreen> {
  bool _refreshing = false;

  // 20261226 gjw THE LIST GROWS AS IT SCROLLS. It shows [_page] episodes at
  // a time and adds a page whenever its end comes into view, reaching back
  // into the feed past the episodes kept (FeedArchive). Without the feed
  // to hand yet, reaching the end fetches it, once.

  static const _page = 20;
  int _shown = _page;
  bool _fetchingFeed = false;
  String? _feedError;
  late final _filter = TextEditingController(text: widget.initialFilter);

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final podcast = provider.stations
        .where((s) => s.id == widget.podcastId)
        .firstOrNull;

    // Deleted from under the page, e.g. on another device and then synced.

    if (podcast == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('This podcast is no longer saved.')),
      );
    }

    final query = _filter.text.trim().toLowerCase();
    final casts = [
      for (final c in provider.episodesOf(podcast.id))
        if (castMatches(c, query)) c,
    ];
    final kept = {for (final c in provider.castsOf(podcast.id)) c.guid};
    final filtered = query.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(podcast.name),
        actions: [
          if (casts.any((c) => kept.contains(c.guid)))
            _skipAll(provider, podcast, [
              for (final c in casts)
                if (kept.contains(c.guid)) c,
            ], filtered),
          // 20261028 gjw The podcast's Properties live here, so its row on
          // Stations has the one button, as a station's has.
          MarkdownTooltip(
            message: '''

            **Properties**

            Rename this podcast, give it an icon, see its feed's details, or
            update them from the feed.

            ''',
            child: IconButton(
              icon: const Icon(Icons.tune),
              onPressed: () => editStationProperties(context, podcast),
            ),
          ),
          MarkdownTooltip(
            message: '''

            **Refresh**

            Fetch this podcast's feed from its publisher now, to pick up any
            new episodes. Your progress and skipped episodes are kept.

            ''',
            child: IconButton(
              icon: _refreshing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh),
              onPressed: _refreshing ? null : () => _refresh(provider),
            ),
          ),
        ],
      ),
      // 20261016 gjw The timeline sits at the TOP of the body, as on the
      // Stations screen, not in bottomNavigationBar. A floating SnackBar —
      // "Saved … to your stations" follows the listener here from Search —
      // is laid out above the bottom bar, and when it would not fit Scaffold
      // threw mid-layout: the list was never laid out and the page showed
      // no casts, no titles and no show notes.
      body: Column(
        children: [
          EpisodeFilter(controller: _filter, onChanged: () => setState(() {})),
          const CastControls(),
          Expanded(child: _casts(provider, podcast, casts)),
        ],
      ),
    );
  }

  /// The episodes the filter shows, under the page's header.

  Widget _casts(AppProvider provider, Station podcast, List<Cast> casts) {
    final shown = casts.length < _shown ? casts.length : _shown;
    final more =
        casts.length > shown ||
        (!provider.hasBackCatalogue(podcast.id) && casts.length >= _page);

    return NowPlayingBuilder(
      builder: (context, now) => ValueListenableBuilder<int>(
        valueListenable: CastDownloads.changes,
        builder: (context, _, _) => ListView.builder(
          itemCount: shown + 1 + (more ? 1 : 0),
          itemBuilder: (context, i) {
            if (i == 0) {
              return _header(provider, podcast, unmatched: casts.isEmpty);
            }
            if (i > shown) return _more(provider, podcast, casts.length);
            final cast = casts[i - 1];
            final current =
                now.isCurrent(podcast.id) && now.isCurrentCast(cast.guid);

            return SwipeToSkip(
              key: ValueKey(cast.guid),
              skipped: cast.disabled,
              onSkip: (skip) =>
                  provider.setCastDisabled(podcast.id, cast.guid, skip),
              child: _tile(provider, podcast, cast, now, current),
            );
          },
        ),
      ),
    );
  }

  /// The list's last row while there is more: built only once scrolled
  /// into view, which is the signal to show the next page, fetching the
  /// feed first when it is not to hand.

  Widget _more(AppProvider provider, Station podcast, int available) {
    final error = _feedError;
    if (error == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (available > _shown) {
          setState(() => _shown += _page);
        } else if (!_fetchingFeed) {
          _fetchFeed(provider, podcast);
        }
      });
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: error == null
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                'Could not fetch older episodes. Refresh to try again.',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
      ),
    );
  }

  Future<void> _fetchFeed(AppProvider provider, Station podcast) async {
    setState(() => _fetchingFeed = true);
    final error = await provider.refreshPodcast(podcast.id);
    if (!mounted) return;
    setState(() {
      _fetchingFeed = false;
      _feedError = error;
    });
  }

  Widget _tile(
    AppProvider provider,
    Station podcast,
    Cast cast,
    NowPlaying now,
    bool current,
  ) => CastTile(
    cast: cast,
    current: current,
    playing: now.playing,
    onTap: () => current
        ? (now.playing ? Player.handler.pause() : Player.handler.play())
        : _play(provider, podcast, cast.guid),
    onEnabled: (on) => provider.setCastDisabled(podcast.id, cast.guid, !on),
    onPlayed: (played) => provider.setCastPlayed(podcast.id, cast.guid, played),
    onInfo: () => showCastNotes(context, podcast: podcast, cast: cast),
    offline: CastDownloads.supported
        ? (
            kept: CastDownloads.isKept(cast.audioUrl),
            downloading: CastDownloads.isDownloading(cast.audioUrl),
            progress: CastDownloads.progressOf(cast.audioUrl),
          )
        : null,
    onOffline: () => _toggleOffline(provider, podcast, cast),
  );

  Future<void> _toggleOffline(
    AppProvider provider,
    Station podcast,
    Cast cast,
  ) async {
    final url = cast.audioUrl;
    if (CastDownloads.isKept(url) || CastDownloads.isDownloading(url)) {
      await provider.dropOffline(cast);
      if (mounted) showPositiveSnackBar(context, 'Deleted from this device.');

      return;
    }
    final error = await provider.keepOffline(podcast.id, cast.guid);
    if (!mounted) return;
    if (error != null) {
      await showErrorDialog(
        context,
        title: 'Could not keep this episode offline',
        message: error,
      );
    } else if (CastDownloads.isKept(url)) {
      showPositiveSnackBar(context, 'Kept offline: ${cast.title}');
    }
  }

  /// Skip every cast shown, or, once all are skipped, bring them all back.
  ///
  /// 20261025 gjw Only the casts the filter shows: a filter for a topic, then
  /// Skip all, skips that topic and leaves the rest of the podcast alone.
  ///
  /// 20261016 gjw One tap for a podcast followed for its next episode only,
  /// where the back catalogue is not wanted. Offered as its own undo, since
  /// putting twenty switches back by hand is not.

  Widget _skipAll(
    AppProvider provider,
    Station podcast,
    List<Cast> casts,
    bool filtered,
  ) {
    final which = filtered ? 'episode the filter shows' : 'episode';
    final allSkipped = casts.every((c) => c.disabled);

    return MarkdownTooltip(
      message: allSkipped
          ? '''

            **Unskip all**

            Put every $which back in the podcast's turn, so it plays them
            again, newest first. Episodes already heard stay heard.

            '''
          : '''

            **Skip all**

            Skip every $which, so the podcast plays none of them. A tap on
            an episode still plays it.

            ''',
      child: TextButton.icon(
        icon: Icon(allSkipped ? Icons.playlist_add_check : Icons.block),
        label: Text(allSkipped ? 'Unskip all' : 'Skip all'),
        onPressed: () => _setAllSkipped(
          provider,
          podcast,
          !allSkipped,
          only: filtered ? {for (final c in casts) c.guid} : null,
        ),
      ),
    );
  }

  Future<void> _setAllSkipped(
    AppProvider provider,
    Station podcast,
    bool skip, {
    Set<String>? only,
  }) async {
    final error = await provider.setAllCastsDisabled(
      podcast.id,
      skip,
      only: only,
    );
    if (!mounted) return;
    if (error != null) {
      await showErrorDialog(
        context,
        title: 'Saved on this device only',
        message: 'The change could not be written to your Pod.\n\n$error',
      );

      return;
    }
    showPositiveSnackBar(
      context,
      only != null
          ? '${only.length} ${only.length == 1 ? 'episode' : 'episodes'} '
                '${skip ? 'skipped' : 'unskipped'}.'
          : skip
          ? 'Every episode of ${podcast.name} is skipped.'
          : 'No episodes skipped.',
    );
  }

  Widget _header(
    AppProvider provider,
    Station podcast, {
    required bool unmatched,
  }) {
    final cs = Theme.of(context).colorScheme;
    final casts = provider.castsOf(podcast.id);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            podcastDetails(
              podcast,
              toPlay: provider.castsToPlay(podcast.id),
              total: casts.length,
            ),
            style: TextStyle(color: cs.onSurfaceVariant),
          ),
          if (podcast.description case final about?) ...[
            const Gap(8),
            PodcastDescription(about),
          ],
          const Gap(8),
          Text(
            casts.isEmpty
                ? 'No episodes yet. Refresh to fetch them from the publisher.'
                : unmatched
                ? 'No episode matches the filter. Clear it to list them all.'
                : 'Tap the podcast in Stations to carry on with the episode '
                      'you were part-way through, or else the latest still to '
                      'hear. When one finishes, what plays next is chosen in '
                      'Settings. Played episodes stay here, greyed, as do '
                      'skipped episodes. Double tap an episode\'s play button '
                      'to mark it played or not, and its information button '
                      'to skip it or bring it back. The button under that '
                      'keeps the episode on this device to play offline, '
                      'until it is played. Scroll on for older episodes.',
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Future<void> _play(AppProvider provider, Station podcast, String guid) async {
    try {
      await provider.playCast(podcast.id, guid);
    } catch (e) {
      if (!mounted) return;
      await showErrorDialog(
        context,
        title: 'Cannot play this episode',
        message:
            'The publisher\'s server did not deliver it. It may have been '
            'withdrawn; Refresh fetches the current list.\n\n$e',
      );
    }
  }

  Future<void> _refresh(AppProvider provider) async {
    setState(() => _refreshing = true);
    final error = await provider.refreshPodcast(widget.podcastId);
    if (!mounted) return;
    setState(() {
      _refreshing = false;
      _feedError = null;
    });

    if (error != null) {
      await showErrorDialog(
        context,
        title: 'Could not refresh',
        message: 'The episodes below are as they were.\n\n$error',
      );

      return;
    }
    showPositiveSnackBar(context, 'Episodes are up to date.');
  }
}
