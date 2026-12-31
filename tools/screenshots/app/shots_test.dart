import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_app/components/lists/list_item_tile.dart';
import 'package:mml_app/components/player/full_player.dart';
import 'package:mml_app/mml_app.dart';
import 'package:mml_app/models/livestreams/livestream.dart';
import 'package:mml_app/models/records/id3_tag_filter.dart';
import 'package:mml_app/models/records/record.dart';
import 'package:mml_app/services/common/api.dart';
import 'package:mml_app/services/common/router.dart';
import 'package:mml_app/services/player/mml_audio_handler.dart';
import 'package:mml_app/services/player/player.dart';
import 'package:mml_app/services/player/player_repeat_mode.dart';
import 'package:mml_app/services/player/player_state.dart' as mml;
import 'package:mml_app/services/settings/appearance.dart';
import 'package:mml_app/view_models/livestreams/overview.dart';
import 'package:mml_app/view_models/main/main.dart';
import 'package:mml_app/view_models/playlists/overview.dart';
import 'package:sqflite/sqflite.dart';

final env = Platform.environment;
final lang = env['L'] ?? 'de';
final dark = env['DARK'] == '1';
final data = jsonDecode(File('../art/data.json').readAsStringSync())[lang] as Map<String, dynamic>;
const days = [0, 0, 0, 3, 3, 7, 7, 12, 12, 18, 24, 31, 38, 45];
final records = [
  for (final (i, r) in (data['rec'] as List).indexed)
    {
      'recordId': 'r$i', 'checksum': 'k$i', 'title': r[0], 'artist': r[1], 'artistId': 'ar${r[1]}',
      'album': r[2], 'albumId': 'al${r[2]}', 'genre': r[3], 'genreId': 'g${r[3]}', 'cover': 'c${r[4]}.png',
      'trackNumber': i % 3 + 1,
      'duration': (r[4] == 8 ? 1865000.0 : 176000.0) + (i * 37 % 100) * 1000, 'hasTranscript': true,
      'date': DateTime.utc(2026, 12, 20).subtract(Duration(days: days[i])).toIso8601String(),
    },
];
final live = [
  for (final (i, t) in (data['live'] as List).indexed) {'recordId': 'l$i', 'title': t, 'state': i == 2 ? 1 : 2, 'kind': i == 1 ? 1 : 0},
];
Map page(List l) => {'items': l, 'totalCount': l.length};

class Api implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async {
    final p = o.uri.path;
    Object? body;
    var code = 200;
    List named(String id, String key, String out) => [
      for (final n in {for (final r in records) r[key]}) {id: '$n', out: n},
    ];
    if (p.endsWith('record/list')) {
      final f = (o.queryParameters['filter'] ?? '').toString().toLowerCase();
      final g = (o.data is Map ? o.data['genres'] as List? : null) ?? [];
      final l = [for (final r in records) if ((f.isEmpty || '${r['title']} ${r['artist']} ${r['album']}'.toLowerCase().contains(f)) && (g.isEmpty || g.contains(r['genreId']) || g.contains(r['genre']))) r];
      body = {'items': l.skip(int.parse('${o.queryParameters['skip'] ?? 0}')).toList(), 'totalCount': l.length};
    } else if (p.endsWith('livestream/list')) {
      body = page(env['NOLIVE'] == '1' ? [] : live);
    } else if (p.endsWith('/peaks')) {
      final r = Random(4);
      body = [for (var i = 0; i < 200; i++) (30 + 45 * sin(i / 9).abs() * sin(i / 31 + .5).abs() + r.nextInt(26)).round()];
    } else if (p.endsWith('/transcript')) {
      body = {'text': data['text']};
    } else if (p.endsWith('/similar')) {
      body = page(records.skip(3).toList());
    } else if (p.endsWith('genre/genres')) {
      body = page(named('genreId', 'genre', 'name'));
    } else if (p.endsWith('artist/artists')) {
      body = page(named('artistId', 'artist', 'name'));
    } else if (p.endsWith('ai/status')) {
      body = {'enabled': true};
    } else if (p.endsWith('group/mine') || p.endsWith('share/links')) {
      body = [];
    } else if (p.endsWith('identity/client/')) {
      body = {'registered': true, 'approved': true};
    } else {
      code = 404;
      body = {};
    }
    return ResponseBody.fromString(jsonEncode(body), code, headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
  }
}

class Handler extends Fake implements MMLAudioHandler {
  @override
  Record? currentRecord;
  @override
  double currentSeekPosition = 0;
  @override
  bool isPlaying = true;
  @override
  bool get isLoading => false;
  @override
  bool get isWaiting => false;
  @override
  bool get isUnreachable => false;
  @override
  bool get isLive => currentRecord is Livestream;
  @override
  Duration get liveDelay => Duration.zero;
  @override
  final ValueNotifier<Widget?> liveVideo = ValueNotifier(null);
  @override
  PlayerRepeatMode repeat = PlayerRepeatMode.none;
  @override
  bool shuffle = false;
  @override
  double speed = 1;
  @override
  String? filter;
  @override
  ID3TagFilter? tagFilter;
  @override
  Future<List<Record>> upcoming({int count = 10}) async => [for (final r in records.skip(1)) Record.fromJson(r)];
}

final boundary = GlobalKey();

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final m = binding.defaultBinaryMessenger;
  setUpAll(() async {
    final fonts = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final f in fonts) {
      final l = FontLoader(f['family']);
      for (final a in f['fonts']) {
        l.addFont(rootBundle.load(a['asset']));
      }
      await l.load();
    }
    for (final family in ['Roboto', 'CupertinoSystemText', 'CupertinoSystemDisplay', '.SF Pro Text', '.SF Pro Display', '.SF UI Text', '.SF UI Display']) {
    final roboto = FontLoader(family);
    for (final w in ['Light', 'Regular', 'Medium', 'Bold']) {
      roboto.addFont(Future.value(ByteData.sublistView(File('../art/fonts/Roboto-$w.ttf').readAsBytesSync())));
    }
    await roboto.load();
    }
    await initializeDateFormatting();
    Intl.defaultLocale = lang;
    final sym = FontLoader('Sym')..addFont(Future.value(ByteData.sublistView(File('../art/fonts/symbols.ttf').readAsBytesSync())));
    await sym.load();
  });

  testWidgets('shots', (tester) async {
    debugDisableShadows = false;
    if (env['IOS'] == '1') debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final spec = (env['SIZE'] ?? '1080x1920@2.625').split('@');
    final [w, h] = spec[0].split('x').map(double.parse).toList();
    final dpr = double.parse(spec[1]);
    final top = double.parse(env['TOP'] ?? '30');
    tester.view.physicalSize = Size(w, h);
    tester.view.devicePixelRatio = dpr;
    tester.view.padding = FakeViewPadding(top: top * dpr, bottom: double.parse(env['BOTTOM'] ?? '16') * dpr);
    final tmp = Directory.systemTemp.createTempSync('shots');
    m.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => tmp.path);
    m.setMockMethodCallHandler(const MethodChannel('de.wekode.mml'), (_) async => null);
    databaseFactory = databaseFactorySqflitePlugin;
    final lists = {1: [0, 3, 7, 11], 2: [9, 13, 10, 0], 3: [13, 5, 3, 8], 4: [5, 6], 5: [12, 7, 10, 9], 6: [3, 4, 13]};
    m.setMockMethodCallHandler(const MethodChannel('com.tekartik.sqflite'), (c) async {
      final a = c.arguments is Map ? c.arguments as Map : {};
      final sql = '${a['sql']}';
      if (c.method == 'getDatabasesPath') return tmp.path;
      if (c.method == 'openDatabase') return {'id': 1};
      if (c.method != 'query') return null;
      if (sql.contains('user_version')) return [{'user_version': 6}];
      if (sql.contains('recordViewSettings')) return [{'id': 1, 'genre': 1, 'album': 1, 'language': 0, 'tracknumber': 0, 'cover': 1}];
      if (sql.contains('FavoriteSync')) return [{'enabled': 0, 'confirmedEnabled': 0, 'changedAt': 0, 'uploadPending': 0, 'transferRevision': 0}];
      if (sql.contains('COUNT')) return [{'COUNT(*)': 6}];
      if (sql.contains('records r')) {
        final id = (a['arguments'] as List).first as int;
        return [for (final i in lists[id]!) {...records[i]}..addAll({'playlistId': id, 'playlistName': data['list'][id - 1], 'tracknumber': 1, 'duration': '${records[i]['duration']}'})..remove('date')];
      }
      if (sql.contains('playlists')) return [for (final (i, n) in (data['list'] as List).indexed) {'id': i + 1, 'name': n, 'uuid': 'u$i'}];
      return [];
    });
    FlutterSecureStorage.setMockInitialValues({
      'language': lang,
      'themeMode': dark ? 'dark' : 'light', 'serverName': 'media.example.org', 'a': 'token', 'showLivestreams': env['NOLIVE'] == '1' ? 'false' : 'true',
      'playlistGrid': 'true', 'clientName': data['name'], 'privacyConsent': '{"version":1,"sent":true}', 'showOnlineStatus': 'false',
    });
    ApiService.shotAdapter = Api();
    ApiService.getInstance().initDio(Dio(), false);
    await tester.runAsync(() => AppearanceService.getInstance().init().timeout(const Duration(seconds: 3), onTimeout: () {}));
    print('LANG ${AppearanceService.getInstance().language}');

    Future<void> settle([int n = 12]) async {
      for (var i = 0; i < n; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await tester.pump(const Duration(milliseconds: 120));
      }
    }

    Future<void> shot(String name) async {
      await settle();
      final b = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final img = await b.toImage(pixelRatio: dpr);
        final png = (await img.toByteData(format: ui.ImageByteFormat.png))!;
        File('${env['OUT']}/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png.buffer.asUint8List());
      });
      print('shot $name');
    }

    final only = (env['ONLY'] ?? '').split(',');
    final handler = Handler();
    final service = PlayerService.getInstance()
      ..audioHandler = handler
      ..playerState = mml.PlayerState(handler);
    void playing(Record? r, double pos) {
      handler
        ..currentRecord = r
        ..currentSeekPosition = pos;
      service.isOpen.value = r != null;
      service.onRecordChanged.add(r);
      service.playerState?.update();
    }

    await tester.pumpWidget(RepaintBoundary(key: boundary, child: const MMLApp()));
    for (var i = 0; i < 13; i++) {
      await tester.runAsync(() => precacheImage(FileImage(File(i == 12 ? '../art/stage.png' : '../art/covers/c$i.png')), boundary.currentContext!));
    }
    await settle(4);
    final router = RouterService.getInstance();
    router.navigatorKey.currentState!.pushReplacementNamed(MainViewModel.route);
    await settle();
    playing(Record.fromJson(records[0]), 71000);
    await shot('list');

    if (only.contains('list')) exit(0);
    FullPlayer.open(router.navigatorKey.currentContext!);
    await settle();
    await shot('player');
    playing(Record.fromJson(records[13]), 71000);
    await shot('player2');
    playing(Record.fromJson(records[0]), 71000);
    await settle();
    final tabs = find.byType(InkWell);
    print('tabs ${tabs.evaluate().length}');
    await tester.tap(find.text({'de': 'Text', 'en': 'Text', 'ru': 'Текст', 'uk': 'Текст'}[lang]!).first);
    await shot('text');
    router.navigatorKey.currentState!.pop();
    await settle();

    router.pushNestedRoute(PlaylistViewModel.route);
    await shot('playlists');
    if (env['NOLIVE'] == '1') exit(0);
    router.pushNestedRoute(LivestreamsViewModel.route);
    await settle();
    handler.liveVideo.value = Image.file(File('../art/stage.png'), fit: BoxFit.cover);
    playing(Livestream.fromJson(live[1]), 0);
    await shot('livelist');
    FullPlayer.open(router.navigatorKey.currentContext!);
    await shot('live');
    debugDisableShadows = true;
    exit(0);
  });
}
