/// RadioPod — application scaffold configuration.
///
// Time-stamp: <Monday 2026-11-16 08:16:59 +1100 Graham Williams>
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

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:solidpod/solidpod.dart';
import 'package:solidui/solidui.dart';

import 'package:radiopod/constants/app.dart';
import 'package:radiopod/models/station.dart';
import 'package:radiopod/screens/playlists_screen.dart';
import 'package:radiopod/screens/search_screen.dart';
import 'package:radiopod/screens/settings_screen.dart';
import 'package:radiopod/screens/stations_screen.dart';
import 'package:radiopod/screens/stations_widgets/new_station_dialog.dart';
import 'package:radiopod/screens/transfer_screen.dart';
import 'package:radiopod/services/app_provider.dart'
    show AppProvider, PodcastLibrary, StartupPhase;
import 'package:radiopod/services/captions/caption_service.dart';
import 'package:radiopod/services/captions/speech_model.dart';
import 'package:radiopod/services/player.dart';
import 'package:radiopod/services/station_lookup.dart';
import 'package:radiopod/utils/sleep_timer_text.dart';
import 'package:radiopod/widgets/caption_area.dart';
import 'package:radiopod/widgets/caption_panel.dart';
import 'package:radiopod/widgets/copy_to_pod_offer.dart';
import 'package:radiopod/widgets/error_dialog.dart';
import 'package:radiopod/widgets/podcast_refresh_action.dart';

const appScaffold = AppScaffold();

/// Index of the Stations tab in the menu below, which owns the New station
/// action in the app bar.

const _stationsTab = 0;

class AppScaffold extends StatefulWidget {
  const AppScaffold({super.key});

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  /// Which tab is showing, so an action can belong to one screen.
  ///
  /// The app bar is shared by every screen, but New station only makes sense
  /// on Stations. It was first tried as a floating button on the list
  /// itself, which sat over the last station — the same overlap that had to
  /// be undone when the now-playing bar was removed.

  int _tab = _stationsTab;

  /// The station on air, for the CC button: it appears once a station has
  /// been started, and is greyed out when that station's language has no
  /// speech model. Only a change of station or of its language rebuilds,
  /// and the stream is built once, not per build, so each rebuild does not
  /// open a fresh subscription to the media session.
  ///
  /// Only touched where captions exist, which also keeps widget tests — run
  /// with no media session at all — clear of Player.handler.

  late final Stream<Station?> _station = CaptionService.instance.supported
      ? Player.handler.currentStation.distinct(
          (a, b) => a?.id == b?.id && a?.language == b?.language,
        )
      : Stream.value(null);

  /// Whole minutes left on the sleep timer, or null when none is set.
  ///
  /// Mirrored into State so the app bar can show it. SleepTimer notifies
  /// only when the MINUTE changes, so this rebuilds the scaffold once a
  /// minute rather than once a second.

  int? _sleepMinutes;

  /// Add a station by hand.
  ///
  /// Lives here rather than in StationsScreen because the app bar is built
  /// here. The dialog constructs the station and this saves it, so the
  /// dialog needs no provider. The duplicate test is the same stream-URL
  /// match the library uses everywhere else.

  Future<void> _newStation() async {
    final provider = context.read<AppProvider>();
    final station = await showNewStationDialog(
      context,
      isDuplicate: provider.isSaved,
    );
    if (station == null || !mounted) return;

    await provider.addStation(station);
    unawaited(fillFromRadioBrowser(provider, station.id));
    if (!mounted) return;
    showPositiveSnackBar(
      context,
      'Added ${station.name} to the top of your stations.',
    );
  }

  /// Keeps episode progress moving between devices through the Pod.
  ///
  /// 20261017 gjw Progress is written when the app leaves the screen, as it
  /// may then be closed or frozen, and read back when it returns, so an
  /// episode heard on the phone carries on from the same place here.

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initKeys());
    _lifecycle = AppLifecycleListener(
      onInactive: () => unawaited(context.read<AppProvider>().flushCasts()),
      onResume: () => unawaited(context.read<AppProvider>().syncCasts()),
    );

    _sleepMinutes = Player.sleepTimer.minutesLeft.value;
    Player.sleepTimer.minutesLeft.addListener(_onSleepTick);
  }

  @override
  void dispose() {
    // The timer OUTLIVES this scaffold and keeps counting — that is the
    // point of it. Only the listener goes.

    Player.sleepTimer.minutesLeft.removeListener(_onSleepTick);
    _lifecycle.dispose();
    super.dispose();
  }

  void _toggleSleepTimer() {
    final timer = Player.sleepTimer;
    final started = timer.toggle();

    showPositiveSnackBar(
      context,
      started
          ? 'Playback will stop in ${sleepTimerLabel(timer.defaultDuration)}'
          : 'Sleep timer turned off',
    );
  }

  void _onSleepTick() {
    if (!mounted) return;
    setState(() => _sleepMinutes = Player.sleepTimer.minutesLeft.value);
  }

  Future<void> _initKeys() async {
    final provider = context.read<AppProvider>();
    provider.setStartupPhase(StartupPhase.unlocking);
    try {
      // 20260921 gjw No WebID means the user tapped Continue at the login
      // screen. That is a supported way to run RadioPod, not a failure, so
      // skip the security key — there is nothing to decrypt — and load the
      // library straight from the device. Returning early here, as this did
      // before, left someone who chose Continue with a permanently empty
      // Stations list and no way to tell why.

      final webId = await getWebId();
      final hasWebId = webId != null && webId.isNotEmpty;

      // 20261004 gjw A STORED WEBID IS NOT A SESSION.
      //
      // `getWebId()` reports only that a WebID sits in secure storage.
      // `isUserLoggedIn()` also requires a non-expired access token, and the
      // two part company once a token ages out: the WebID is still there, so
      // this used to decide "logged in", prompt for the security key, and
      // display the WebID while every operation behind the prompt failed
      // with "Authentication data not available. Please login first". No key
      // the user typed could have worked.
      //
      // Short-circuited deliberately, so someone who tapped Continue — no
      // WebID — never reaches isUserLoggedIn and never touches the keychain.
      // That is what the note below is protecting.

      final loggedIn = hasWebId && await isUserLoggedIn();

      if (hasWebId && !loggedIn) {
        provider.markSessionExpired();

        if (!mounted) return;

        // Worth interrupting for: the app is about to behave differently
        // from how it was left, and the remedy is a deliberate act.

        await showErrorDialog(
          context,
          title: 'Your Pod session has expired',
          message:
              'You are not currently connected to your Solid Pod where your '
              'station lists are stored for access across your devices and '
              'for sharing with other users.\n\n'
              'RadioPod will use the copy of the list of your stations '
              'held on this device and any updates will not be updated '
              'to your Pod at this time.\n\n'
              'Log in again from the profile menu to reconnect to your Pod.',
        );

        if (!mounted) return;
      }

      // 20260922 gjw Tell the provider what we just found out rather than
      // letting it ask solidpod again. `isUserLoggedIn` starts by probing the
      // keychain with a real write and delete; on a macOS Developer ID build
      // with no embedded provisioning profile that probe lands in the legacy
      // login keychain and macOS demands the keychain password. Asking twice
      // meant two prompts before the app had drawn anything, which is what
      // made RadioPod unusable on macOS while todopod only prompted at login.

      provider.setLoggedIn(loggedIn);

      // 20261002 gjw Ask for the security key AT MOST ONCE a session.
      //
      // solidui's key screen is fullscreen, and its Cancel runs
      // `pushReplacement(context, widget.child)` — the child being this very
      // AppScaffold. Cancelling therefore rebuilt the scaffold, whose
      // initState called _initKeys again, which prompted again: an endless
      // loop with no way into the app, and no way out of it on a restart
      // either, since the Pod session persists.
      //
      // getKeyFromUserIfRequired returns void and cannot say whether the key
      // was entered or the prompt dismissed, so ask the key store afterwards.
      // Still no key means dismissed — or a failure, which wants the same
      // treatment: let them into the app on the device library instead of
      // asking again.

      if (loggedIn) {
        if (provider.claimKeyPrompt()) {
          if (!mounted) return;
          await getKeyFromUserIfRequired(context, widget);
          if (!mounted) return;
        }

        // Checked by EVERY instance, not only the one that prompted. The
        // scaffold Cancel builds gets here having skipped the prompt, and
        // without this it would load from the Pod it cannot decrypt and
        // throw twice over.

        if (!await KeyManager.hasSecurityKey()) {
          provider.declineKeyPrompt();
          if (!mounted) return;
        } else {
          // 20261014 gjw Tell the footer NOW. solidui checks the key once as
          // the scaffold is first drawn, before the prompt has been answered,
          // so it reads "not saved" and lagged until some later check. The
          // provider is set first so its onKeyStatusChanged sees no change
          // and does not start a second load alongside the one below.

          provider.setKeySaved(true);
          securityKeyNotifier.updateStatus(true);
        }
      }

      provider.setStartupPhase(StartupPhase.loading);
      await provider.load();
    } on Exception catch (e) {
      debugPrint('[AppScaffold] key/load error: $e');
    } finally {
      provider.setStartupPhase(StartupPhase.ready);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Only rebuild this scaffold when isKeySaved, or whether there are any
    // podcasts to refresh, changes — not on every AppProvider notify, which
    // happens on loads, edits and imports. A record compares by value.

    return Selector<AppProvider, ({bool isKeySaved, bool hasPodcasts})>(
      selector: (_, p) => (
        isKeySaved: p.isKeySaved,
        hasPodcasts: p.stations.any((s) => s.isPodcast),
      ),
      builder: (context, state, _) => ValueListenableBuilder<bool>(
        valueListenable: CaptionService.instance.active,
        builder: (context, captionsOn, _) => StreamBuilder<Station?>(
          stream: _station,
          builder: (context, station) => _scaffold(
            context,
            isKeySaved: state.isKeySaved,
            hasPodcasts: state.hasPodcasts,
            captionsOn: captionsOn,
            station: station.data,
          ),
        ),
      ),
    );
  }

  /// The CC button.
  ///
  /// GREYED OUT, NOT HIDDEN, for a station in a language captions cannot
  /// do. Hiding it would make the button come and go as the listener moves
  /// between stations, with no clue why; greyed, it stays in its place and
  /// its tooltip, or a tap, says what is missing. SolidAppBarAction has no
  /// disabled state, so the grey is the theme's disabled colour and the tap
  /// only explains.

  SolidAppBarAction _captionsAction(
    BuildContext context, {
    required bool captionsOn,
    required Station? station,
  }) {
    final model = speechModelFor(station);
    final language = station?.language?.trim() ?? '';

    return SolidAppBarAction(
      id: 'captions',
      icon: captionsOn
          ? Icons.closed_caption
          : Icons.closed_caption_off_outlined,
      visible: CaptionService.instance.supported && station != null,
      color: model == null
          ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38)
          : null,
      tooltip: model == null
          ? '''

              **Live captions unavailable**

              Captions are available for stations that broadcast in English
              or Chinese. ${language.isEmpty ? 'This station does not say what language it is in.' : 'This station is listed as $language.'}

              '''
          : captionsOn
          ? '''

              **Captions are on**

              Tap to turn them off.

              '''
          : '''

              **Live captions**

              Show what is being said on the station, transcribed on this
              device as you listen. Nothing is sent anywhere to be
              transcribed.

              The words also replace the station name on the lock screen,
              with the station and programme on the line below.

              This station uses the ${model.language} speech model, of
              ${model.sizeLabel}, which is downloaded the first time.

              ''',
      onPressed: () => model == null
          ? showCaptionsUnavailable(context, station)
          : toggleCaptions(context),
    );
  }

  Widget _scaffold(
    BuildContext context, {
    required bool isKeySaved,
    required bool hasPodcasts,
    required bool captionsOn,
    required Station? station,
  }) => SolidScaffold(
    aboutConfig: SolidAboutConfig(
      applicationName: appName,
      applicationIcon: Image.asset(
        'assets/images/app_icon.png',
        width: 64,
        height: 64,
      ),
      applicationLegalese: '''

          © 2026 Togaware Pty Ltd

          ''',
      text: '''

          RadioPod plays internet radio and keeps your station library and
          playlists encrypted in your personal Solid Pod, so your listening
          stays under your control. Your Solid Pod can be hosted on any Solid
          server and, being encrypted, your data is protected against casual
          access by anyone, including the server administrators.

          ### Key features

          - Search the community-run Radio-Browser station database
          - Follow podcasts from the open Podcast Index, resuming each episode
            where you left off
          - Save stations and group them into playlists
          - Import and export M3U and PLS playlist files
          - Android Auto and Apple CarPlay support for browsing and playing
            while driving
          - Background playback with lock screen and headset controls
          - Live captions for English and Chinese stations, recognised on the
            device, on iOS and macOS
          - Runs on Android, iOS, Linux, macOS, Windows and the web
          - Security key management for encrypted data
          - Theme switching (light / dark / system)

          ### Privacy

          RadioPod collects nothing and reports nothing. The only third
          parties it contacts are Radio-Browser and Podcast Index, and only
          when you search — the search text and an app name are all that are
          sent. Live captions, when you first switch them on, download a
          speech model; recognition then happens on your device. RadioPod
          deliberately does not call the Radio-Browser
          click-reporting endpoint, so no record of what you listen to leaves
          your device. Stations and podcasts are played straight from the
          broadcaster or publisher. Your stations, podcasts, playlists and
          listening are never shared.

          For more information, visit the
          [RadioPod](https://github.com/gjwgit/radiopod) GitHub repository and
          our [Australian Solid Community](https://solidcommunity.au) web site.

          ''',
      docsUrl: 'https://gjwgit.github.io/radiopod',
    ),
    themeToggle: const SolidThemeToggleConfig(enabled: true),
    appBar: SolidAppBarConfig(
      title: appName,
      versionConfig: const SolidVersionConfig(
        changelogUrl:
            'https://github.com/gjwgit/radiopod/blob/dev/CHANGELOG.md',
      ),
      // 20261017 gjw Refresh from Pod lives in the profile menu, offered
      // only while logged in, above Change POD Password.

      onRefreshFromPod: context.read<AppProvider>().refreshFromPod,
      actions: [
        // Captions belong to what is playing, not to any one screen, so
        // the button lives in the app bar that every screen shares, and
        // appears once a station has been started. The rows are already
        // full — logo, name, song, and a trailing action that differs by
        // screen — and a button on the playing row would vanish the
        // moment the list scrolled it away.

        _captionsAction(context, captionsOn: captionsOn, station: station),

        // 20260925 gjw Hidden with `visible` rather than left out of the
        // list, as SolidAppBarAction documents: that keeps its id
        // registered, so it returns to its place in the user's own
        // ordering instead of jumping to the end when it reappears.
        SolidAppBarAction(
          id: 'new-station',
          icon: Icons.add,
          visible: _tab == _stationsTab,
          tooltip: '''

              **New station**

              Add a station manually, specifically for a station that
              Radio-Browser does not list.

              You will give it a name, the stream address, and optionally a
              logo. It is saved to your library only: nothing is submitted to
              Radio-Browser or anywhere else.

              ''',
          onPressed: _newStation,
        ),
        // 20261006 gjw A PLAIN ON/OFF SWITCH. How long it runs for is
        // a Settings choice made once; deciding to sleep is nightly and
        // costs one tap. The bar can only carry an icon, so the time
        // remaining lives in the tooltip.
        //
        // A timer glyph, not a moon: bedtime_outlined read as the dark
        // mode toggle sitting a few icons away.

        SolidAppBarAction(
          id: 'sleep-timer',
          icon: _sleepMinutes == null ? Icons.timer_outlined : Icons.timer,
          color: _sleepMinutes == null
              ? null
              : Theme.of(context).colorScheme.primary,
          tooltip:
              '''

              **Sleep timer**

              Tap to keep playing for
              ${sleepTimerLabel(Player.sleepTimer.defaultDuration)} and then
              fade out and stop. Tap again to turn it off, which also brings
              back the volume if it is already fading. Playback
              ${sleepTimerSummary(Player.sleepTimer.remaining)}.

              Change how long it runs in Settings. Only playback stops — the
              app stays open, so a station is one tap away again.

              ''',
          onPressed: _toggleSleepTimer,
        ),
        buildPodcastRefreshAction(context: context, visible: hasPodcasts),
      ],
    ),
    onMenuSelected: (i) => setState(() => _tab = i),
    menu: [
      const SolidMenuItem(
        title: 'Stations',
        icon: Icons.radio,
        tooltip:
            '**Stations**\n\n'
            'Every station you have saved. Tap one to start listening.\n\n'
            'Drag a station by the grip on the right to put the list in '
            'the order you want. That order is saved, and is the order '
            'the car and an export see. Dragging is unavailable while '
            'the filter box has something in it. Swipe a station to the '
            'left to delete it, or to the right to choose the playlists '
            'it is in. Pull the list down to refresh it from your Pod '
            'and check your podcasts for new episodes.\n\n'
            'The filter matches names, and for a podcast its description '
            'and the titles and show notes of its episodes, so a topic '
            'finds the podcast that covered it.',
        child: CaptionArea(child: StationsScreen()),
      ),
      const SolidMenuItem(
        title: 'Playlists',
        icon: Icons.queue_music,
        tooltip:
            '**Playlists**\n\n'
            'Group your stations into named lists. Playlists are the '
            'folders Android Auto and CarPlay show you while driving. '
            'Manage playlists ticks stations into them.',
        child: CaptionArea(child: PlaylistsScreen()),
      ),
      const SolidMenuItem(
        title: 'Subscribe',
        icon: Icons.search,
        tooltip:
            '**Subscribe**\n\n'
            'Find radio stations in the community-run Radio-Browser '
            'database, and podcasts in the open Podcast Index, and '
            'subscribe to the ones you like. Only your search text is '
            'sent.',
        child: CaptionArea(child: SearchScreen()),
      ),
      const SolidMenuItem(
        title: 'Import/Export',
        icon: Icons.save_alt,
        tooltip:
            '**Import/Export**\n\n'
            'Import and export playlists in the open M3U and PLS formats.',
        child: CaptionArea(child: TransferScreen()),
      ),
      const SolidMenuItem(
        title: 'Settings',
        icon: Icons.settings,
        tooltip:
            '**Settings**\n\n'
            'Privacy, the offline station cache and preferences.',
        child: CaptionArea(child: SettingsScreen()),
      ),
    ],

    statusBar: SolidStatusBarConfig(
      loginStatus: const SolidLoginStatus(),
      serverInfo: const SolidServerInfo(
        serverUri: SolidConfig.defaultServerUrl,
      ),
      securityKeyStatus: SolidSecurityKeyStatus(
        isKeySaved: isKeySaved,
        title: 'RadioPod Security Keys',
        tooltip:
            '**Security Keys**\n\n'
            'Manage your Solid Pod encryption key.\n'
            'Tap to view, change or forget the key.',
        onKeyStatusChanged: (hasKey) {
          final provider = context.read<AppProvider>();
          final wasKeySaved = provider.isKeySaved;
          provider.setKeySaved(hasKey);
          if (hasKey && !wasKeySaved) {
            // A key appearing means the user has just logged in and
            // unlocked, so the library may have moved from the device to
            // the Pod. This is the one place re-asking solidpod is worth
            // its keychain access, because the answer has genuinely
            // changed and the user is already in a login flow.

            provider.resolveSource().then((_) => provider.load()).then((_) {
              if (mounted) offerCopyToPod(this.context);
            });
          }
        },
      ),
    ),
  );
}
