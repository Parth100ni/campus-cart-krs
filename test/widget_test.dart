import 'dart:io';
import 'package:campus_cart/main.dart';
import 'package:campus_cart/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Search matches product, category and either seller', () {
    expect(search('  qUICk PRint ', 'Study', true).first.id, 0);
    expect(search('paper lane', 'Café', false), isEmpty);
    expect(search('', 'All', true).first.price, 65);
    for (final p in products) {
      expect(products[p.id], same(p));
      expect(p.offers.last.price, lessThan(p.mrp));
    }
  });
  test('Seller keys, quantity limits, delivery and immutable receipts', () {
    final s = Shop()..session('guest');
    s.adjust('0:0', 2);
    s.adjust('0:1', 1);
    s.adjust('1:0', 1);
    expect(s.subtotal, 356);
    s.adjust('0:1', -1);
    expect(s.subtotal, 257);
    expect(s.wait, 12);
    expect(s.savings, 63);
    expect(s.place(-1), isNull);
    final o = s.place(1)!;
    expect(o['total'], 282);
    expect(s.bag, isEmpty);
    expect(s.place(0), isNull);
    s.adjust('0:0', 30);
    expect(s.count, 9);
    expect(o['lines'].first['qty'], 2);
    s.adjust('0:0', -20);
    expect(s.count, 0);
    s.adjust('1:0', 1);
    expect(s.place(0)!['total'], 79);
  });
  test('The simulated clock cannot move past either end', () {
    expect(
      [
        for (final t in [-1, 0, 9999, 10000, 29999, 30000, 100000]) stage(0, t),
      ],
      [0, 0, 0, 1, 2, 3, 3],
    );
    expect(steps(true).last, 'Delivered');
    expect(steps(false).last, 'Collected');
  });
  test('Profiles survive a restart and keep guest data separate', () async {
    final dir = await Directory.systemTemp.createTemp('campus_cart_test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/shop.json');
    final s = Shop();
    await s.restore(file);
    expect(s.authenticate('invalid', '1234', 'Dev', true), isNotNull);
    expect(s.authenticate('A@example.org', '4321', 'Dev', true), isNull);
    s.heart(0);
    s.adjust('0:1', 1);
    s.place(0);
    s.rename('Asha');
    s.session('guest');
    expect(s.saved, isEmpty);
    expect(s.orders, isEmpty);
    s.session(null);
    await s.pending;
    expect(s.storageWarning, false);
    final next = Shop();
    await next.restore(file);
    expect(next.authenticate('a@example.org', '4321', 'Dev', true), isNotNull);
    expect(next.authenticate('a@example.org', '2222', '', false), isNotNull);
    expect(next.authenticate('a@example.org', '4321', '', false), isNull);
    expect(next.saved, [0]);
    expect(next.orders.single['total'], 99);
    expect(next.profile['name'], 'Asha');
    await next.pending;
    await file.writeAsString('bad input');
    final recovery = Shop();
    await recovery.restore(file);
    expect(recovery.storageWarning, isTrue);
  });
  testWidgets('Guest can browse, compare, cancel, buy and reopen history', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = Shop()..ready = true;
    await tester.pumpWidget(CampusCart(s));
    Future<void> tap(String label) async {
      final f = find.text(label).first;
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap('Sign in');
    expect(find.text('Enter a valid demo email.'), findsOneWidget);
    await tap('Explore as guest');
    await tap('Study');
    await tap('Star notebook');
    await tap('Quick Print');
    await tap('Add to bag  ·  ₹99');
    await tap('Bag');
    await tap('Review checkout');
    await tap('Delivery');
    await tap('Place demo order');
    await tap('Go back');
    expect(s.count, 1);
    await tap('Place demo order');
    await tap('Confirm');
    expect(s.orders.first['total'], 124);
    await tap('Back to shop');
    await tap('Profile');
    await tap('Order history');
    expect(find.textContaining('Order #1001'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap('Sign out');
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
