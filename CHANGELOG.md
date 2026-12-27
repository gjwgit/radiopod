# RadioPod Change Log

Noted below are the high level changes for the app. Each update
includes a short user-oriented description, version number, date, and
developer.

See the [Install
Guide](https://gjwgit.github.io/radiopod/INSTALL.html) for
installation instructions on any platform.

Contributions are welcome. Visit
[github](https://github.com/gjwgit/radiopod) to submit an issue or,
even better, fork the repository yourself, update the code, and submit
a Pull Request.

We make this project available for free so if you appreciate the app
then please show some ❤️ and tap on the star at
[GitHub](https://github.com/gjwgit/radiopod) to support our work.

This app is implemented by [Graham
Williams](https://togaware.com/Graham.Williams.html).

## 2.8 Fullscreen Styles

+ Splash of logo and title at start-up, solidui 2.4.0 [2.8.4 20261227 gjw]
+ Settings can hide the fullscreen clock's seconds [2.8.3 20261227 gjw]
+ Fullscreen clock shows seconds and the day and date [2.8.2 20261227 gjw]
+ Fullscreen starts the first station if none chosen [2.8.1 20261226 gjw]
+ Four fullscreen styles; exit restores the window first [2.8.0 20261226 gjw]

## 2.7 Offline Episodes

+ Episode row buttons fit on the desktop again [2.7.1 20261226 gjw]
+ Keep episodes offline till heard, scroll to older ones [2.7.0 20261226 gjw]

## 2.6 Fullscreen

+ Fullscreen view: drifting logo, rings, no burn in [2.6.0 20261226 gjw]

## 2.5 Material UI

+ Pod login record now kept by solidui 2.3 [2.5.18 20261224 gjw]
+ Say Unlocking your Pod at start up only with a Pod login [2.5.17 20261224 gjw]
+ Paste a stream URL into Subscribe to add a station [2.5.16 20261223 gjw]
+ Hey Google, play a station, playlist or tag by voice [2.5.15 20261223 gjw]
+ Start into app if no Pod, else Login page if timed out [2.5.14 20261223 gjw]
+ Share a playlist with others on their Pods [2.5.13 20261216 tonypioneer]
+ Subscribe keeps its search and lists the station on air [2.5.12 20261215 gjw]
+ ABC Radio National is the first starter station [2.5.11 20261215 gjw]
+ README: log in from the Profile menu at the top right [2.5.10 20261213 gjw]
+ Drop the XWayland workaround, fixed in Flutter 3.50.3 [2.5.9 20261213 gjw]
+ Radio | Podcast toggle on the Stations page [2.5.8 20261210 gjw]
+ Edge-to-edge display on every Android version [2.5.7 20261124 gjw]
+ Car marks the station on air in its lists [2.5.6 20261123 gjw]
+ Deleting a station on air removes it for good [2.5.5 20261123 gjw]
+ Scroll to the current station on PLAY [2.5.4 20261123 gjw]
+ Bug fix: Episode progress syncing between devices [2.5.3 20261123 gjw]
+ Retain current stations in view [2.5.2 20261123 gjw]
+ Android toolchain for Flutter 3.50, newer preferences [2.5.1 20261121 gjw]
+ Move to material_ui with solidui 2.0.0 [2.5.0 20261121 gjw]

## 2.4 Refresh Android release

+ Builds again, on flutter/material until solidui moves [2.4.7 20261121 gjw]
+ Desktop window fills on scaled Wayland, Flutter 3.50 [2.4.6 20261120 gjw]
+ Car station list no longer empty at connect [2.4.5 20261119 gjw]
+ Swipe right for a station's playlists [2.4.4 20261116 gjw]
+ Narrower error and expired Pod login popups [2.4.3 20261115 gjw]
+ Earbuds put in their case leave a Play button, not Stop [2.4.2 20261112 gjw]
+ Sleep timer restarts in full after a stop or pause [2.4.1 20261112 gjw]
+ Prepare next android release. [2.4.0 20261106 gjw]

## 2.3 Migrate to using copier for templates

+ Updated templates and documentation. [2.3.3 20261106 gjw]
+ Earbuds put away after sleep stay silent [2.3.2 20261031 gjw]
+ Install Guide store links, no aab or ipa downloads [2.3.1 20261031 gjw]
+ Using copier [2.3.0 20261030 gjw]

## 2.2 Improvement to Podcast Workflows

+ CI builds linux just once now [2.2.12 20261029 gjw]
+ Flatpak installer for GNU/Linux built with the others [2.2.11 20261028 gjw]
+ Info button only on phones, solidui 1.5.15 login fixes [2.2.10 20261028 gjw]
+ One info button: track on air, details, edit in place [2.2.9 20261028 gjw]
+ Pull down Stations to refresh from Pod and podcasts [2.2.8 20261028 gjw]
+ Station row buttons shown on narrower windows [2.2.7 20261026 gjw]
+ Episodes: double tap play for played, info for skip [2.2.6 20261026 gjw]
+ Earbuds put away no longer start the phone's speaker [2.2.5 20261026 gjw]
+ Play starts first podcast, Playlists get Play and Info [2.2.4 20261026 gjw]
+ Podcast rows in Playlists show episodes to play [2.2.3 20261026 gjw]
+ Tap an empty podcast plays the next station [2.2.2 20261026 gjw]
+ Manage playlists grid, filter on Playlists [2.2.1 20261025 gjw]
+ Podcast description, episode info, Search Subscribe [2.2.0 20261025 gjw]

## 2.1 Tidy up import/export and fine tune

+ Settings chooses what plays when an episode finishes [2.1.15 20261024 gjw]
+ Every tooltip is Markdown with a title, solidui 1.5.13 [2.1.14 20261024 gjw]
+ Next and Previous pass over a podcast with nothing left [2.1.13 20261023 gjw]
+ Podcasts pause for other sound, playback resumes after [2.1.12 20261023 gjw]
+ Remove code left unused by the Next and Previous change [2.1.11 20261023 gjw]
+ Swipe episode left to skip, right to bring it back [2.1.10 20261023 gjw]
+ Larger podcast skip buttons for a small phone [2.1.9 20261023 gjw]
+ Swipe station left to delete or remove from playlist [2.1.8 20261023 gjw]
+ Next/Previous move to next station while a podcast plays [2.1.7 20261023 gjw]
+ No error popup tapping another station while connecting [2.1.6 20261022 gjw]
+ Login status bar on narrower windows, solidui 1.5.12 [2.1.5 20261022 gjw]
+ Sleep timer resets on Stop, not on switching station [2.1.4 20261022 gjw]
+ Update to solidui 1.5.11 [2.1.3 20261021 gjw]
+ Write casts to Pod once at startup, not once per podcast [2.1.2 20261021 gjw]
+ Exports named in lowercase with a date, radiopod_20261021 [2.1.1 20261021 gjw]
+ Import/Export page by direction, OPML beside M3U/PLS [2.1.0 20261021 gjw]

## 2.0 Podcasts

+ Rows begin Radio or Podcast; podcasts say 2 to play [2.0.19 20261019 gjw]
+ Say "Nothing left to play", not a stream error [2.0.18 20261018 gjw]
+ Podcast with no episodes left moves to next station [2.0.17 20261018 gjw]
+ Episode length from the audio, not the feed [2.0.16 20261018 gjw]
+ Fix Android start-up hang from shared_preferences 2.5 [2.0.15 20261018 gjw]
+ Search info button shows details, podcast description [2.0.14 20261018 gjw]
+ Logos fetched once and kept, not on each play [2.0.13 20261018 gjw]
+ make upload_android sends the bundle to Play testing [2.0.12 20261018 gjw]
+ Tap a podcast to resume a part-heard episode [2.0.11 20261018 gjw]
+ Starting an episode picks up progress from other devices [2.0.10 20261017 gjw]
+ Episode progress reaches Pod while playing, read on return [2.0.9 20261017 gjw]
+ Podcast properties update from the feed, no reconnect switch [2.0.8 20261017 gjw]
+ Toolbar refreshes podcasts, say episodes not casts [2.0.7 20261017 gjw]
+ Split the provider and audio handler to keep under 300 lines [2.0.6 20261017 gjw]
+ Refresh says when not logged in rather than up to date [2.0.5 20261016 gjw]
+ Import and export podcasts as OPML [2.0.4 20261016 gjw]
+ Show what is playing in the empty Stations filter box [2.0.3 20261016 gjw]
+ Resume a cast 5 seconds back from where it was left [2.0.2 20261016 gjw]
+ Skip all, or unskip all, of a podcast's casts [2.0.1 20261016 gjw]
+ Podcasts: Podcast Index, tap to play, resume, skip, seek [2.0.0 20261016 gjw]

## 1.5 Starter stations

+ Keep stations saved before login, offer to copy them to Pod [1.5.13 20261015 gjw]
+ Search by location, @sydney news to combine with keywords [1.5.12 20261015 gjw]
+ Show saved security key in footer early, solidui 1.5.7 [1.5.11 20261014 gjw]
+ Fill in hand-added station details from Radio-Browser [1.5.10 20261014 gjw]
+ Explain a station that refuses your country [1.5.9 20261014 gjw]
+ Sleep timer fades out over its last 30 seconds [1.5.8 20261013 gjw]
+ Keep the security key after a Session Expired login [1.5.7 20261013 gjw]
+ Stop and Play button beside Filter and Search [1.5.6 20261013 gjw]
+ Optionally start the sleep timer on playing [1.5.5 20261013 gjw]
+ Bump solidui 1.5.4 solidpod 1.1.1 [1.5.4 20261011 gjw]
+ Update to solidui 1.5.3 Login and Register share a row [1.5.3 20261009 gjw]
+ Station actions become buttons on a wide screen [1.5.2 20261008 gjw]
+ Starter stations now include lounge and classical [1.5.1 20261008 gjw]
+ An empty library starts with three popular stations [1.5.0 20261008 gjw]

## 1.4 Sleep timer

+ Update solidui 1.4.5 no login flash when skipped [1.4.2 20261007 gjw]
+ Fix the double spinner when starting up [1.4.1 20261007 gjw]
+ Sleep timer stops playback after a set time [1.4.0 20261006 gjw]

## 1.3 Skip login is enabled by default and Android Auto is working

+ Fix the car dropping back to the list on Next [1.3.9 20261006 gjw]
+ Fix the car display stalling on a song change [1.3.8 20261006 gjw]
+ Drag to reorder the playlists themselves [1.3.7 20261005 gjw]
+ Drag to reorder the stations within a playlist [1.3.6 20261005 gjw]
+ Keep station logos in the car's browse list [1.3.5 20261005 gjw]
+ Chosen station icon shows on the car's Now Playing [1.3.4 20261005 gjw]
+ Update solidui 1.4.4 wavy menu lines if logged in [1.3.3 20261005 gjw]
+ Update solidui 1.4.3 indicates if logged in [1.3.2 20261004 gjw]
+ An expired Pod session no longer asks for a key [1.3.1 20261004 gjw]
+ Update to solidui 1.4.0 with skip Login [1.3.0 20261002 gjw]

## 1.2 Add support for Apple CarPlay

+ Add initial support for Apple CarPlay [1.2.0 20261002 tonypioneer]

## 1.1 Feature Tuning

+ Retain logo on playing station [1.1.23 20261002 tonypioneer]
+ Cancelling the security key no longer loops [1.1.22 20261002 gjw]
+ Fix the iOS login, broken by a stripped symbol [1.1.21 20260929 gjw]
+ Diagnostics cover a login failing early [1.1.20 20260929 gjw]
+ Settings reports why a login did not complete [1.1.19 20260929 gjw]
+ iOS App Store build tested and working [1.1.18 20260928 gjw]
+ iOS App Store build, and a build number that increments [1.1.17 20260928 gjw]
+ Update a saved station from Radio-Browser [1.1.16 20260925 gjw]
+ Station addresses in Properties open on a tap [1.1.15 20260925 gjw]
+ Add a station manually from the app bar [1.1.14 20260925 gjw]
+ Station properties now show the stream details [1.1.13 20260925 gjw]
+ Icon is the dial and waves alone, on transparency [1.1.12 20260924 gjw]
+ Test snap install [1.1.11 20260924 gjw]
+ Update to solidui to allow CONTINUE without secrets [1.1.10 20260924 gjw]
+ Web: switching station stops the one already playing [1.1.9 20260924 gjw]
+ Web: Stop really stops, and switching station works [1.1.8 20260924 gjw]
+ Web: station logos show instead of falling back to a
  glyph [1.1.7 20260924 gjw]
+ Snap: allow the keyring access a Pod login needs [1.1.6 20260924 gjw]
+ Snap: play audio again, by finding libmpv's blas and
  lapack [1.1.5 20260924 gjw]
+ A stopped station shows its icon again, not a play button [1.1.4 20260923 gjw]
+ Station icons no longer flicker while a stream plays [1.1.3 20260923 gjw]
+ Station Properties: rename, set an icon, reconnect option [1.1.2 20260923 gjw]
+ Stations saved from Search go to the top of the list [1.1.1 20260923 gjw]
+ Playing row is now player, replacing the overlapping card [1.1.0 20260923 gjw]

## 1.0 Functional App

+ Stop no longer makes the station stop itself again [1.0.17 20260923 gjw]
+ Linux: Stop responds at once and Play restarts the
  stream [1.0.16 20260923 gjw]
+ Adaptive Android icon so it shows properly in Android
  Auto [1.0.15 20260923 gjw]
+ Android Auto opens on a scrollable station list [1.0.14 20260923 gjw]
+ Rounded icon with transparency for Linux and macOS [1.0.13 20260923 gjw]
+ New app artwork: a tuner dial receiving a signal [1.0.12 20260923 gjw]
+ macOS: ship app icon instead of default Flutter logo [1.0.11 20260923 gjw]
+ macOS: allow the plain http streams most stations use [1.0.10 20260923 gjw]
+ macOS: stop asking the keychain before the login screen [1.0.9 20260922 gjw]
+ Avoid Impeller rendering for now [1.0.8 20260922 gjw]
+ macOS: unsandbox the Release entitlements WIP [1.0.7 20260922 gjw]
+ Mark HLS streams and show one Search result per stream [1.0.6 20260922 gjw]
+ Move to the next station when a stream ends, or reconnect [1.0.5 20260922 gjw]
+ Drag stations into your own order on the Stations screen [1.0.4 20260922 gjw]
+ Add support for macOS installer builds [1.0.3 20260922 gjw]
+ Generated all icons [1.0.2 20260921 gjw]
+ Add snapcraft config to build a snap [1.0.1 20260921 gjw]
+ Save data locally if not logged in [1.0.0 20260921 gjw]

## 0.0 Initial App

+ Display title of playing track [0.0.9 20260921 gjw]
+ Privacy page naming exactly what leaves the device [0.0.8 20260921 gjw]
+ libmpv playback backend for GNU/Linux and Windows [0.0.7 20260921 gjw]
+ Background playback with notification and headset
  controls [0.0.6 20260921 gjw]
+ Android Auto browse tree of playlists and all stations [0.0.5 20260921 gjw]
+ Import and export M3U, M3U8 and PLS playlist files [0.0.4 20260921 gjw]
+ Search the Radio-Browser database by station name or
  genre [0.0.3 20260921 gjw]
+ Station library and playlists stored encrypted on the Pod [0.0.2 20260921 gjw]
+ Initial app skeleton from the todopod solidui template [0.0.1 20260920 gjw]
