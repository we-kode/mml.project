import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:dio/dio.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mml_admin/admin_app.dart';
import 'package:provider/provider.dart';
import 'package:mml_admin/services/common/api.dart';
import 'package:mml_admin/services/common/router.dart';
import 'package:mml_admin/services/settings/appearance.dart';
import 'package:mml_admin/view_models/clients/overview.dart';
import 'package:mml_admin/view_models/groups/overview.dart';
import 'package:mml_admin/view_models/main/main.dart';
import 'package:mml_admin/view_models/statistics/statistics.dart';
import 'package:mml_admin/view_models/users/overview.dart';

final env = Platform.environment;
final data = jsonDecode(File('../art/data.json').readAsStringSync())['en'] as Map<String, dynamic>;
const days = [0, 0, 0, 3, 3, 7, 7, 12, 12, 18, 24, 31, 38, 45];
Map g(String n, [bool d = false]) => {'id': 'g$n', 'name': n, 'isDefault': d, 'isDeletable': true};
final groups = [g('Everyone', true), g('Family'), g('Choir'), g('Children'), g('Study group')];
final records = [
  for (final (i, r) in (data['rec'] as List).indexed)
    {
      'recordId': 'r$i', 'ownerInstance': '', 'title': r[0], 'artist': r[1], 'album': r[2], 'albumId': 'al${r[2]}', 'genre': r[3], 'cover': 'democover${'${r[4]}'.padLeft(7, '0')}.jpg',
      'trackNumber': i % 3 + 1, 'bitrate': 192, 'duration': (r[4] == 8 ? 1865000.0 : 176000.0) + (i * 37 % 100) * 1000,
      'locked': false, 'hasTranscript': true, 'groups': [groups[0], if (i % 3 == 0) groups[2], if (r[4] == 2) groups[3], if (r[4] == 8) groups[4]],
      'date': DateTime.utc(2026, 12, 20).subtract(Duration(days: days[i])).toIso8601String(),
    },
];
final clients = [
  for (final (i, (n, d, gr)) in [
    ('Emma Winter', 'Phone', [0, 1]), ('Kitchen tablet', 'Tablet', [0, 1, 3]), ('Paul Sommer', 'Phone', [0, 2]), ('Nora Lindqvist', 'Phone', [0, 2, 4]),
    ('Rehearsal room', 'Tablet', [2]), ('Theo Berger', 'Phone', [0, 4]), ('Car radio', 'Phone', [1]), ('Ida Holm', 'Tablet', [0, 3]), ('Living room', 'Tablet', [0, 1]),
  ].indexed)
    {'clientId': 'c$i', 'displayName': n, 'deviceIdentifier': d, 'isOnline': i % 3 != 2, 'isListening': i == 0 || i == 4, 'isApproved': true,
     'lastTokenRefreshDate': DateTime(2026, 12, 20, 18).subtract(Duration(hours: i * 7)).toIso8601String(), 'groups': [for (final x in gr) groups[x]]},
];
final users = [
  for (final (i, (n, r)) in [('emma', 'Superadmin'), ('paul', 'Editor'), ('nora', 'Editor'), ('theo', 'Device manager'), ('ida', 'Statistics')].indexed)
    {'id': i + 1, 'name': n, 'isConfirmed': true, 'canResetPassword': true, 'isDeletable': i > 0, 'roles': [{'id': i + 1, 'name': r, 'permissions': []}]},
];
Map page(List l) => {'items': l, 'totalCount': l.length};
final rnd = Random(7);
bool signedIn = false;
final unknown = <String>{};

class Api implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}
  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async {
    final p = o.uri.path.replaceFirst('/api/v1.0', '');
    Object? body;
    var code = 200;
    final from = DateTime(2026, 12, 1);
    kpis(double f) => {'plays': (4210 * f).round(), 'completedPlays': (3390 * f).round(), 'skips': (390 * f).round(), 'listenedSeconds': (1130400 * f).round(), 'livestreamSeconds': (212400 * f).round(), 'distinctRecords': (286 * f).round(), 'catalogueRecords': 412, 'averageActiveListeners': 38.4 * f, 'topTenPlays': (1240 * f).round(), 'discoveredRecords': (24 * f).round()};
    top(List names, [List? details]) => [for (final (i, n) in names.indexed) {'id': 't$i', 'name': n, 'detail': details?[i], 'plays': 420 - i * 47, 'completedPlays': 350 - i * 41, 'skips': 12 + i * 3, 'previousPlays': 360 - i * 40, 'listenedSeconds': 90000 - i * 9400}];
    final genres = {for (final r in records) '${r['genre']}'}.toList();
    switch (p) {
      case '/identity/connect/userinfo':
        if (signedIn) {
          body = users[0];
        } else {
          code = 404;
          body = {};
        }
      case '/identity/user/permissions':
        body = {'permissions': ['*'], 'isSuperadmin': true};
      case '/media/record/list':
        body = page(records);
      case '/identity/client/list':
        body = page(clients);
      case '/identity/group' || '/media/group':
        body = page(groups);
      case '/identity/user/list':
        body = page(users);
      case '/media/cover' || '/media/library/genres':
        body = page([]);
      case '/media/statistics/unplayed':
        body = page(records.take(4).toList());
      case '/media/ai/status':
        body = {'enabled': true, 'semanticSearch': true, 'vectorStoreAvailable': true};
      case '/media/statistics/status':
        body = {'enabled': true, 'retentionDays': 90, 'years': 3, 'firstDay': '2025-01-01T00:00:00Z', 'firstYear': 2025};
      case '/media/statistics/summary':
        body = {'current': kpis(1), 'previous': kpis(.88)};
      case '/media/statistics/timeline':
        body = [for (var i = 0; i < 31; i++) {'date': from.add(Duration(days: i)).toIso8601String(), 'plays': 95 + (i % 7 == 5 ? 95 : 0) + (i * 2.2).round() + rnd.nextInt(26), 'listenedSeconds': 30000 + i * 400 + rnd.nextInt(9000), 'activeListeners': 28.0 + i % 7 * 3, 'livestreamListeners': i % 7 == 5 ? 22.0 : 3.0}];
      case '/media/statistics/top':
        body = switch (o.queryParameters['dimension']) {
          'genre' => top(genres),
          'artist' => top({for (final r in records) r['artist']}.toList()),
          'album' => top({for (final r in records) r['album']}.toList()),
          'language' => top(['en', 'de']),
          _ => top([for (final r in records.take(8)) r['title']], [for (final r in records.take(8)) r['artist']]),
        };
      case '/media/statistics/trends':
        body = {'rising': top(genres.take(3).toList()), 'falling': []};
      case '/media/statistics/discovered':
        body = top([for (final r in records.skip(5).take(6)) r['title']], [for (final r in records.skip(5).take(6)) r['artist']]);
      case '/media/statistics/genres':
        body = {'buckets': [for (var i = 0; i < 10; i++) from.add(Duration(days: i * 3)).toIso8601String()], 'totals': [for (var i = 0; i < 10; i++) 400 + i * 12], 'genres': [for (final (j, n) in genres.take(5).indexed) {'id': 'g$j', 'name': n, 'plays': [for (var i = 0; i < 10; i++) 130 - j * 20 + rnd.nextInt(24)]}]};
      case '/media/statistics/heatmap':
        body = [for (var r = 0; r < 7; r++) for (var h = 0; h < 24; h++) {'row': r, 'column': h, 'plays': (40 * exp(-pow(h - 19, 2) / 12) + 18 * exp(-pow(h - 8, 2) / 6) + (r == 6 ? 20 * exp(-pow(h - 11, 2) / 6) : 0)).round(), 'listenedSeconds': 100, 'averageListeners': 14 * exp(-pow(h - 19, 2) / 12) + 6 * exp(-pow(h - 8, 2) / 6) + (r == 6 ? 9 * exp(-pow(h - 11, 2) / 6) : 0)}];
      case '/media/statistics/livestreams':
        body = [];
      default:
        unknown.add('${o.method} $p');
        code = 404;
        body = {};
    }
    return ResponseBody.fromString(jsonEncode(body), code, headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
  }
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final m = binding.defaultBinaryMessenger;
  setUpAll(() async {
    for (final f in jsonDecode(await rootBundle.loadString('FontManifest.json')) as List) {
      final l = FontLoader(f['family']);
      for (final a in f['fonts']) {
        l.addFont(rootBundle.load(a['asset']));
      }
      await l.load();
    }
    for (final family in ['Roboto', 'Segoe UI']) {
      final l = FontLoader(family);
      for (final w in ['Light', 'Regular', 'Medium', 'Bold']) {
        l.addFont(Future.value(ByteData.sublistView(File('../art/fonts/Roboto-$w.ttf').readAsBytesSync())));
      }
      await l.load();
    }
    await initializeDateFormatting();
    Intl.defaultLocale = 'en';
  });

  testWidgets('shots', (tester) async {
    final boundary = GlobalKey();
    debugDisableShadows = false;
    tester.view.physicalSize = const Size(2400, 1350);
    tester.view.devicePixelRatio = 1.5;
    final tmp = Directory.systemTemp.createTempSync('shots');
    m.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => tmp.path);
    FlutterSecureStorage.setMockInitialValues({'language': 'en', 'themeMode': env['DARK'] == '1' ? 'dark' : 'light', 'serverName': 'media.example.org', 'a': 'token', 'ae': '2099-01-01T00:00:00Z'});
    ApiService.shotAdapter = Api();
    ApiService.getInstance().initDio(Dio(), false);
    await tester.runAsync(() => AppearanceService.getInstance().init().timeout(const Duration(seconds: 3), onTimeout: () {}));
    Future<void> settle([int n = 14]) async {
      for (var i = 0; i < n; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await tester.pump(const Duration(milliseconds: 120));
      }
    }

    Future<void> shot(String name) async {
      await settle();
      while (tester.takeException() != null) {}
      final b = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final png = (await (await b.toImage(pixelRatio: 1.5)).toByteData(format: ui.ImageByteFormat.png))!;
        File('${env['OUT']}/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png.buffer.asUint8List());
      });
      print('shot $name');
    }

    await tester.pumpWidget(RepaintBoundary(key: boundary, child: const AdminApp()));
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(() => precacheImage(ResizeImage(FileImage(File('../art/covers/c$i.png')), width: 400), boundary.currentContext!));
    }
    await shot('login');
    signedIn = true;
    RouterService.getInstance().navigatorKey.currentState!.pushReplacementNamed(MainViewModel.route);
    await shot('records');
    for (final (name, route) in [('clients', ClientsViewModel.route), ('groups', GroupsOverviewViewModel.route), ('admins', UsersOverviewViewModel.route), ('statistics', StatisticsViewModel.route)]) {
      Provider.of<MainViewModel>(tester.element(find.byType(NavigationRail)), listen: false).select(route);
      await shot(name);
    }
    print('unknown $unknown');
    exit(0);
  });
}
