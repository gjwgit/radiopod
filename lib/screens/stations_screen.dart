/// StationsScreen — the saved station library.
///
// Time-stamp: <Monday 2026-10-19 16:09:05 +1100 Graham Williams>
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

import 'package:markdown_tooltip/markdown_tooltip.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:radiopod/models/station.dart';
import 'package:radiopod/screens/podcast_screen.dart';
import 'package:radiopod/screens/stations_widgets/kind_toggle.dart';
import 'package:radiopod/screens/stations_widgets/on_air_follower.dart';
import 'package:radiopod/screens/stations_widgets/station_empty_state.dart';
import 'package:radiopod/screens/stations_widgets/station_playlists_dialog.dart';
import 'package:radiopod/screens/stations_widgets/station_properties_dialog.dart';
import 'package:radiopod/screens/stations_widgets/station_pull_refresh.dart';
import 'package:radiopod/services/app_provider.dart';
import 'package:radiopod/services/player.dart';
import 'package:radiopod/services/view_prefs.dart';
import 'package:radiopod/utils/station_filter.dart';
import 'package:radiopod/widgets/app_snack_bar.dart';
import 'package:radiopod/widgets/cast_controls.dart';
import 'package:radiopod/widgets/error_dialog.dart';
import 'package:radiopod/widgets/now_playing.dart';
import 'package:radiopod/widgets/now_playing_stop_button.dart';
import 'package:radiopod/widgets/startup_overlay.dart';
import 'package:radiopod/widgets/station_tile.dart';
import 'package:radiopod/widgets/swipe_to_remove.dart';

/// Every saved station, in the order the user put them in, with a filter box
/// for long libraries.
///
/// The list is NOT alphabetical. Stations are shown in library order and can
/// be dragged into any order the user likes; that order is saved and is what
/// the car and an export see too. Dragging is offered only when the filter
/// box is empty — see [_list] for why.
///
/// Tapping a station starts it with the whole visible list as its queue, so
/// Next and Previous walk the same list the user is looking at.

class StationsScreen extends StatefulWidget {
  const StationsScreen({super.key});

  @override
  State<StationsScreen> createState() => _StationsScreenState();
}

class _StationsScreenState extends State<StationsScreen> {
  final _filter = TextEditingController();
  final _follower = OnAirFollower();

  /// The kinds the Radio | Podcast toggle shows, remembered on the device.

  Set<LibraryKind> _kinds = LibraryKind.values.toSet();

  @override
  void initState() {
    super.initState();
    _loadKinds();
  }

  Future<void> _loadKinds() async {
    final stored = await ViewPrefs.getString(
      ViewPrefs.stationsKinds,
      orElse: '',
    );
    if (!mounted) return;
    setState(() => _kinds = LibraryKind.parse(stored));
  }

  void _setKinds(Set<LibraryKind> kinds) {
    setState(() => _kinds = kinds);
    ViewPrefs.setString(ViewPrefs.stationsKinds, LibraryKind.format(kinds));
  }

  @override
  void dispose() {
    _filter.dispose();
    _follower.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final query = _filter.text.trim().toLowerCase();
    final everyKind = _kinds.length == LibraryKind.values.length;
    final visible = [
      for (final s in provider.stations)
        if (kindShown(s, _kinds) &&
            stationMatches(s, provider.castsOf(s.id), query))
          s,
    ];

    return StartupOverlay(
      phase: provider.startupPhase,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: KindToggle(shown: _kinds, onChanged: _setKinds),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                // 20261016 gjw While something plays, the empty box says
                // what: the station and its song, or the podcast and its
                // cast. It is still the filter — typing replaces the line
                // as any hint is replaced — so nothing is lost, and the
                // usual prompt returns when playback stops.
                Expanded(
                  child: NowPlayingBuilder(
                    builder: (context, now) {
                      final playing = nowPlayingLine(now, provider.stations);

                      return TextField(
                        controller: _filter,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.filter_list),
                          hintText:
                              playing ??
                              'Filter your subscribed stations and episodes. '
                                  'Find new ones in Subscribe.',
                          hintStyle: playing == null
                              ? null
                              : TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                          border: const OutlineInputBorder(),
                          isDense: true,
                          suffixIcon: _filter.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () => setState(_filter.clear),
                                ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                NowPlayingStopButton(
                  stations: provider.stations,
                  first: provider.firstPodcastToPlay,
                  onFirst: (s) => _play(provider, s, provider.stations),
                ),
              ],
            ),
          ),
          const CastControls(),
          Expanded(
            // 20261007 gjw NOTHING HERE WHILE STARTING UP. StartupOverlay is
            // already drawing a spinner and a message over this, and its
            // scrim is translucent, so a second indicator showed through it
            // — lower on screen, because this one centres below the filter
            // box. That was the double animation on launch.
            //
            // Blank rather than the empty state: "No stations yet" glowing
            // through the scrim would be worse than the extra spinner, and
            // is exactly what AppProvider.busy folds isStartingUp in to
            // prevent.
            //
            // 20261028 gjw Pulling the list down refreshes it from the Pod
            // and checks the podcasts; see StationPullRefresh.
            child: provider.isStartingUp
                ? const SizedBox.shrink()
                : StationPullRefresh(
                    builder: (context, pulling) => provider.busy && !pulling
                        ? const Center(child: CircularProgressIndicator())
                        : visible.isEmpty
                        ? PullableFill(
                            child: StationEmptyState(
                              filtered: query.isNotEmpty || !everyKind,
                            ),
                          )
                        : _list(
                            provider,
                            visible,
                            query: query,
                            // A position among only the radio stations, or
                            // only the podcasts, says nothing about where a
                            // row sits among the hidden kind; see [_list].
                            reorderable: query.isEmpty && everyKind,
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  /// The station list, rebuilt as the media session changes so the station
  /// currently on air is highlighted wherever it was started from.
  ///
  /// Dragging is offered only when [reorderable] — that is, when the filter
  /// box is empty. A filtered list shows some stations and hides others, so
  /// a position in it does not say where the station belongs in the library:
  /// dropping between two visible rows would be ambiguous about every hidden
  /// station in the gap. Rather than guess and silently scramble the order,
  /// the handles simply are not there while filtering, and the Stations menu
  /// tooltip says so.
  ///
  /// 20261123 gjw The row on air is kept in view; see [OnAirFollower].

  Widget _list(
    AppProvider provider,
    List<Station> visible, {
    required String query,
    required bool reorderable,
  }) {
    return NowPlayingBuilder(
      builder: (context, now) {
        _follower.follow(
          stationId: now.stationId,
          index: visible.indexWhere((s) => now.isCurrent(s.id)),
          count: visible.length,
          active: now.playing || now.connecting || now.loading,
          query: query,
        );

        Widget row(int i) {
          final station = visible[i];

          return SwipeToRemove(
            key: ValueKey(station.id),
            confirm: () => _askDelete(station),
            onRemove: () => _delete(provider, station),
            onSwipeRight: () => showStationPlaylists(context, station),
            child: OnAirMarker(
              follower: _follower,
              active: now.isCurrent(station.id),
              child: _tile(provider, station, visible, now, i, reorderable),
            ),
          );
        }

        if (!reorderable) {
          return ListView.builder(
            controller: _follower.controller,
            physics: pullableScrollPhysics,
            itemCount: visible.length,
            itemBuilder: (context, i) => row(i),
          );
        }

        return ReorderableListView.builder(
          // 20260922 gjw Handles are supplied explicitly below rather than
          // by the list, so that the rest of the row keeps its normal tap
          // behaviour: with the default handles a long press anywhere on
          // mobile starts a drag, which fights with tapping to play.
          buildDefaultDragHandles: false,
          scrollController: _follower.controller,
          physics: pullableScrollPhysics,
          itemCount: visible.length,
          itemBuilder: (context, i) => row(i),
          onReorderItem: (oldIndex, newIndex) =>
              provider.reorderStation(oldIndex, newIndex),
        );
      },
    );
  }

  /// One station row, its index [i] in [visible] being what a drag reports.

  Widget _tile(
    AppProvider provider,
    Station station,
    List<Station> visible,
    NowPlaying now,
    int i,
    bool reorderable,
  ) {
    final current = now.isCurrent(station.id);

    return StationTile(
      station: station,
      current: current,
      playing: now.playing,
      connecting: now.connecting,
      loading: now.loading,
      paused: now.paused,
      failed: now.failed,
      track: now.track,
      details: station.isPodcast
          ? podcastDetails(
              station,
              toPlay: provider.castsToPlay(station.id),
              total: provider.castsOf(station.id).length,
            )
          : null,

      // Tapping the station on air toggles it; tapping any other row
      // switches to that station.
      onTap: () => current ? _toggle(now) : _play(provider, station, visible),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _actions(provider, station),
          if (reorderable) _dragHandle(i),
        ],
      ),
    );
  }

  /// The grip used to drag a row.
  ///
  /// DELIBERATELY WITHOUT A TOOLTIP. A tooltip is an OverlayPortal, and
  /// reordering re-parents the dragged row; reactivating a portal that is
  /// currently showing asserts with "A _RenderLayoutBuilder was mutated in
  /// _RenderLayoutBuilder.performLayout". The handle is the widget under the
  /// pointer for the whole drag, so its tooltip is the live one. Wrapping it
  /// conditionally is worse still — changing a reorderable row's widget
  /// structure mid-drag unmounts the element and silently cancels the drag.
  /// Drag-to-reorder is documented in the Stations menu tooltip instead.

  Widget _dragHandle(int index) => ReorderableDragStartListener(
    index: index,
    child: const Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Icon(Icons.drag_handle),
    ),
  );

  /// The row's actions: Information, and Delete where there is room.
  ///
  /// 20261008 gjw Measured against the SCREEN rather than the row. See
  /// [rowDeleteMinWidth] for where it changes. 20261028 gjw A narrow screen
  /// had a menu of Information and Delete; it now has the Information
  /// button alone, a swipe left being how a phone deletes.

  Widget _actions(AppProvider provider, Station station) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      // 20261025 gjw The information glyph, not a list, which read as a
      // playlist button. 20261028 gjw ONE button for what a row is and what
      // can be set about it: a podcast's Episodes page carries its
      // Properties, and a station's Properties carries its information.
      if (station.isPodcast)
        _button(
          icon: Icons.info_outline,
          tooltip: '''

          **Episodes**

          What this podcast is about, and its episodes: what each is about,
          how long it runs and how far you got. Skip any you never want to
          hear. Rename the podcast or give it an icon from there too.

          ''',
          onPressed: () => _openCasts(station),
        )
      else
        _button(
          icon: Icons.info_outline,
          tooltip: '''

          **Information**

          Everything known about this station, and while it is on air the
          whole title of what is playing. Rename it here, give it an icon,
          and say what should happen when its stream ends.

          ''',
          onPressed: () => editStationProperties(context, station),
        ),
      if (rowShowsDelete(MediaQuery.sizeOf(context).width))
        _button(
          icon: Icons.delete_outline,
          tooltip: '''

          **Delete station**

          Remove this station from your library and from every playlist it
          appears in. You will be asked to confirm. Swiping the row to the
          left does the same.

          ''',
          onPressed: () => _confirmDelete(provider, station),
        ),
    ],
  );

  /// One action button.
  ///
  /// visualDensity is tightened because the default IconButton is 48 wide,
  /// which pushes a long station name into an ellipsis.

  Widget _button({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) => MarkdownTooltip(
    message: tooltip,
    child: IconButton(
      icon: Icon(icon),
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
    ),
  );

  /// A podcast's page of casts.

  Future<void> _openCasts(Station podcast) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          PodcastScreen(podcastId: podcast.id, initialFilter: _filter.text),
    ),
  );

  /// Stop the station on air, or start it again where it left off.

  Future<void> _toggle(NowPlaying now) =>
      now.playing ? Player.handler.stop() : Player.handler.play();

  Future<void> _play(
    AppProvider provider,
    Station station,
    List<Station> queue,
  ) async {
    try {
      await provider.play(station, queue: queue);
    } catch (e) {
      if (!mounted) return;
      await showPlayError(
        context,
        station: station,
        error: e,
        otherwise: station.isPodcast
            ? 'The episode could not be fetched from the podcast\'s server.'
            : 'The stream could not be reached.\n\n'
                  'Radio stations change and retire their stream addresses, '
                  'so a station saved a while ago may simply be gone. Try '
                  'finding it again in Subscribe.',
      );
    }
  }

  /// Confirm before deleting, because a deleted station also disappears from
  /// every playlist that referenced it.

  Future<void> _confirmDelete(AppProvider provider, Station station) async {
    if (!await _askDelete(station) || !mounted) return;
    await _delete(provider, station);
  }

  /// The confirmation, asked by the Delete action and by a swipe left.

  Future<bool> _askDelete(Station station) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete station?'),
        content: Text(
          '${station.name} will be removed from your library and from every '
          'playlist it appears in.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _delete(AppProvider provider, Station station) async {
    await provider.deleteStation(station.id);
    if (!mounted) return;
    showPositiveSnackBar(context, 'Deleted ${station.name}.');
  }
}

/// The narrowest screen on which a station row shows a Delete button.
///
/// 20261026 gjw It was solidui's narrow/wide threshold (800), so the row
/// changed with the navigation, but a 600 pixel desktop window then went
/// without beside plenty of room. 520 is below such a window and above
/// every phone held upright (360 to 430), which keeps the room for the
/// name and deletes with a swipe left.

const rowDeleteMinWidth = 520.0;

/// Whether a station row has room to show a Delete button.
///
/// 20261008 gjw Pure, and tested, because the alternative is not testable at
/// all: pumping StationsScreen needs a live Player, so a widget test cannot
/// reach this decision.

bool rowShowsDelete(double screenWidth) => screenWidth >= rowDeleteMinWidth;
