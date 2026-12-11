// Optional visual regression helper for the presentation. Run this single file
// from the Flutter project with --dart-define=KRS_FONTS=.../material_fonts.
// It only writes PNGs when a capture directory has been explicitly requested.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:campus_cart/main.dart';
import 'package:campus_cart/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const fontDir = String.fromEnvironment('KRS_FONTS');
const captureDir = String.fromEnvironment('KRS_CAPTURES');

void main() {
  if (fontDir.isEmpty || captureDir.isEmpty) return;
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    Directory(captureDir).createSync(recursive: true);
    Future<void> load(String family, List<String> files) async {
      final loader = FontLoader(family);
      for (final name in files) {
        final bytes = File('$fontDir/$name').readAsBytesSync();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
    }

    await load('Roboto', [
      'roboto-regular.ttf',
      'roboto-medium.ttf',
      'roboto-bold.ttf',
      'roboto-black.ttf',
    ]);
    await load('MaterialIcons', ['materialicons-regular.otf']);
  });
  testWidgets(
    'Capture the campus shopping journey',
    (tester) async {
      tester.view.devicePixelRatio = 3;
      tester.view.physicalSize = const Size(1170, 2532);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final key = GlobalKey();
      final shop = Shop();
      Future<void> frame(
        String name, {
        Rect? region,
        double pixelRatio = 3,
      }) async {
        await tester.pump();
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        // The capture tool crops a layer to export the small app mark.
        // ignore: invalid_use_of_protected_member
        final layer = boundary.layer! as OffsetLayer;
        await tester.runAsync(() async {
          final im = await layer.toImage(
            region ?? (Offset.zero & boundary.size),
            pixelRatio: pixelRatio,
          );
          final raw = (await im.toByteData(format: ui.ImageByteFormat.png))!;
          File('$captureDir/$name.png').writeAsBytesSync(
            raw.buffer.asUint8List(raw.offsetInBytes, raw.lengthInBytes),
          );
          im.dispose();
        });
      }

      Future<void> settle() async {
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 650));
        await tester.pump(const Duration(milliseconds: 300));
      }

      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target.first);
        await tester.pumpAndSettle();
        await tester.tap(target.first);
        await settle();
      }

      await tester.pumpWidget(
        RepaintBoundary(key: key, child: CampusCart(shop)),
      );
      // Android resolves an unspecified family to Roboto. The test renderer
      // resolves it to Ahem. Preserve the production subtree and theme, with
      // Android's real fallback made explicit for custom filled-button text.
      final configured = tester.widget<MaterialApp>(find.byType(MaterialApp));
      final theme = configured.theme!;
      final button = theme.filledButtonTheme.style!;
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: ChangeNotifierProvider<Shop>.value(
            value: shop,
            child: MaterialApp(
              title: configured.title,
              debugShowCheckedModeBanner: false,
              home: configured.home,
              theme: theme.copyWith(
                filledButtonTheme: FilledButtonThemeData(
                  style: button.copyWith(
                    textStyle: WidgetStateProperty.resolveWith(
                      (states) => button.textStyle
                          ?.resolve(states)
                          ?.copyWith(fontFamily: 'Roboto'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await frame('loading');
      final mark = find
          .ancestor(
            of: find.byIcon(Icons.local_mall_rounded),
            matching: find.byType(Container),
          )
          .first;
      final bounds = tester.getRect(mark);
      expect(bounds.width, 42);
      await frame('logo', region: bounds, pixelRatio: 512 / 42);
      await tester.runAsync(() async {
        await precacheImage(
          const AssetImage('assets/catalog.png'),
          tester.element(find.byType(Brand)),
        );
      });
      shop.ready = true;
      shop.session(null);
      await settle();
      await frame('login');
      await tap(find.text('Sign in'));
      expect(find.text('Enter a valid demo email.'), findsOneWidget);
      await frame('error');
      await tap(find.text('Create a demo profile'));
      await frame('register');
      await tap(find.text('Explore as guest'));
      await frame('home');
      final input = find.byType(TextField).first;
      await tester.enterText(input, 'Umbrella');
      await settle();
      expect(find.text('No matches'), findsOneWidget);
      await frame('empty');
      await tap(find.text('Clear filters'));
      await tap(find.text('Study'));
      await frame('category');
      await tester.enterText(input, 'Paper Lane');
      await settle();
      await frame('filtered');
      await tap(find.text('Star notebook'));
      await frame('product');
      await tap(find.text('Quick Print'));
      await frame('compare');
      await tap(find.text('Paper Lane'));
      await tap(find.byTooltip('Save item'));
      await tap(find.textContaining('Add to bag'));
      await tester.pump(const Duration(seconds: 2));
      await settle();
      await tap(find.text('Saved'));
      await frame('saved');
      await tap(find.text('Home'));
      await tester.enterText(input, '');
      await settle();
      await tap(find.text('Café'));
      await tap(find.text('Iced latte'));
      await tap(find.textContaining('Add to bag'));
      await tester.pump(const Duration(seconds: 2));
      await settle();
      await tap(find.text('Bag'));
      await tap(find.byTooltip('Increase'));
      expect(shop.subtotal, 257);
      await frame('cart');
      await tap(find.text('Review checkout'));
      await frame('pickup');
      await tap(find.text('Delivery'));
      expect(find.text('₹282'), findsOneWidget);
      await frame('checkout');
      await tap(find.text('Place demo order'));
      await frame('confirm');
      await tap(find.text('Confirm'));
      await frame('placed');
      // Set an earlier creation timestamp in memory to check the later stages
      // without sleeping through the full simulation.
      shop.orders.first['time'] = DateTime.now().millisecondsSinceEpoch - 21000;
      await tester.pump(const Duration(seconds: 1));
      await frame('tracking');
      shop.orders.first['time'] = DateTime.now().millisecondsSinceEpoch - 31000;
      await tester.pump(const Duration(seconds: 1));
      await frame('delivered');
      await tap(find.text('Back to shop'));
      await tap(find.text('Profile'));
      await frame('profile');
      await tap(find.text('Order history'));
      await frame('history');
      await tester.pumpWidget(const SizedBox());
      shop.dispose();
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}

