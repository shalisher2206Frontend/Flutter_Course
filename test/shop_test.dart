import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shop/main.dart';
import 'package:shop/cart_badge.dart';
import 'package:shop/models/book.dart';
import 'package:shop/models/cart.dart';

void main() {
  test('model owns quantities, totals and duplicate protection', () {
    final cart = Cart();
    var notifications = 0;
    cart.addListener(() => notifications++);
    expect(cart.add(books[0]), true);
    expect(cart.add(books[1]), true);
    expect(cart.add(books[0]), false);
    expect(notifications, 2);
    expect(() => cart.items.add(books[2]), throwsUnsupportedError);
    cart.remove(books[0]);
    expect(cart.count, 1);
    expect(cart.total, 3100);
    cart.increment(books[1]);
    expect(cart.qtyOf(books[1]), 2);
    expect(cart.total, 6200);
    cart.clear();
    expect(cart.count, 0);
    expect(cart.total, 0);
    cart.dispose();
  });

  testWidgets('watch rebuilds 3 times; select 0; removal 1', (tester) async {
    final cart = Cart()..add(books[0]);
    var watchBuilds = 0;
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: cart,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                watchBuilds++;
                return Text('${context.watch<Cart>().count}');
              },
            ),
          ),
        ),
      ),
    );
    watchBuilds = 0;
    for (var i = 0; i < 3; i++) {
      cart.increment(books[0]);
      await tester.pump();
    }
    expect(watchBuilds, 3);
    await tester.pumpWidget(const SizedBox());
    final originalPrint = debugPrint;
    var badgeBuilds = 0;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message == 'badge build') badgeBuilds++;
    };
    addTearDown(() => debugPrint = originalPrint);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: cart,
        child: const MaterialApp(home: Scaffold(body: CartBadge())),
      ),
    );
    badgeBuilds = 0;
    for (var i = 0; i < 3; i++) {
      cart.increment(books[0]);
      await tester.pump();
    }
    expect(badgeBuilds, 0);
    cart.remove(books[0]);
    await tester.pump();
    expect(badgeBuilds, 1);
    debugPrint = originalPrint;
    await tester.pumpWidget(const SizedBox());
    cart.dispose();
  });

  testWidgets('shop actions and screenshots', (tester) async {
    tester.view.physicalSize = const Size(450, 950);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // Use a local system font for readable screenshot text when available.
    final font = File('C:/Windows/Fonts/arial.ttf');
    if (font.existsSync()) {
      final loader = FontLoader('Roboto');
      loader.addFont(
        Future.value(ByteData.sublistView(font.readAsBytesSync())),
      );
      await loader.load();
    }
    final icons = FontLoader('MaterialIcons');
    icons.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
    final cart = Cart();
    const captureKey = Key('capture');
    await tester.pumpWidget(
      RepaintBoundary(
        key: captureKey,
        child: ChangeNotifierProvider.value(value: cart, child: const Shell()),
      ),
    );
    await tester.tap(find.widgetWithText(OutlinedButton, 'Add').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Add').first);
    await tester.pumpAndSettle();
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .clearSnackBars();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(cart.count, 2);
    expect(find.text('Added'), findsNWidgets(2));
    Future<void> capture(String name) async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(captureKey),
      );
      await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(name).writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    await capture('screenshot_books.png');
    await tester.tap(find.byTooltip('Open cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Increase quantity').first);
    await tester.pumpAndSettle();
    expect(cart.total, 11500);
    expect(find.text('4200 ₸ ×2'), findsOneWidget);
    expect(find.text('11500 ₸'), findsOneWidget);
    await capture('screenshot_cart.png');
    await tester.tap(find.text('Clear cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(cart.count, 2);
    await tester.tap(find.byTooltip('Remove book').first);
    await tester.pumpAndSettle();
    expect(cart.count, 1);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Added'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Null Safety');
    await tester.pumpAndSettle();
    expect(find.text('Widgets All the Way Down'), findsNothing);
    expect(find.text('Null Safety for Humans'), findsOneWidget);
    await tester.tap(find.byTooltip('Open cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(cart.count, 0);
    expect(find.text('Cart is empty'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    cart.dispose();
  });
}
