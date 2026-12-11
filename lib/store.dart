import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

// Each product has a cheaper offer and a faster offer. Prices are whole rupees.
typedef Offer = ({String shop, int price, int minutes});

class Product {
  final int id, mrp;
  final String name, category, detail;
  final double rating;
  final List<Offer> offers;
  const Product(
    this.id,
    this.name,
    this.category,
    this.mrp,
    this.rating,
    this.detail,
    this.offers,
  );
  int get price => offers.first.price;
}

const products = [
  Product(
    0,
    'Star notebook',
    'Study',
    110,
    4.8,
    'A5 spiral notebook with 160 ruled pages, a firm back cover and a brass-coloured coil.',
    [
      (shop: 'Paper Lane', price: 89, minutes: 12),
      (shop: 'Quick Print', price: 99, minutes: 5),
    ],
  ),
  Product(
    1,
    'Iced latte',
    'Café',
    100,
    4.7,
    'A chilled 300 ml espresso latte over ice. Contains dairy. Prepared when ordered.',
    [
      (shop: 'Brew Lab', price: 79, minutes: 10),
      (shop: 'Bean Stop', price: 90, minutes: 6),
    ],
  ),
  Product(
    2,
    'Bloom tote',
    'Everyday',
    349,
    4.9,
    'A roomy cotton canvas tote with long handles and a screen-printed flower. Fits A4 files.',
    [
      (shop: 'Studio Loop', price: 249, minutes: 20),
      (shop: 'Thread Co.', price: 279, minutes: 10),
    ],
  ),
  Product(
    3,
    'Sun journal',
    'Study',
    199,
    4.6,
    'A5 hardcover journal with 192 dotted pages and a black elastic closure.',
    [
      (shop: 'Quick Print', price: 149, minutes: 15),
      (shop: 'Paper Lane', price: 169, minutes: 8),
    ],
  ),
  Product(
    4,
    'Choco cookies',
    'Café',
    85,
    4.9,
    'Two chocolate chunk cookies baked in small batches. Contains wheat, dairy and egg. May contain nuts.',
    [
      (shop: 'Crumb Club', price: 65, minutes: 12),
      (shop: 'Brew Lab', price: 75, minutes: 4),
    ],
  ),
  Product(
    5,
    'Steel flask',
    'Everyday',
    599,
    4.7,
    'A 650 ml steel bottle with a carry loop and screw cap. Wash before first use.',
    [
      (shop: 'Studio Loop', price: 449, minutes: 20),
      (shop: 'Campus Store', price: 489, minutes: 9),
    ],
  ),
  Product(
    6,
    'Pastel markers',
    'Study',
    150,
    4.5,
    'Five pastel highlighters with chisel tips for thin lines and wide strokes.',
    [
      (shop: 'Paper Lane', price: 119, minutes: 18),
      (shop: 'Quick Print', price: 129, minutes: 6),
    ],
  ),
  Product(
    7,
    'Paneer toastie',
    'Café',
    120,
    4.8,
    'Grilled sandwich with paneer, peppers and mint chutney. Contains wheat and dairy.',
    [
      (shop: 'Bean Stop', price: 95, minutes: 18),
      (shop: 'Brew Lab', price: 109, minutes: 10),
    ],
  ),
  Product(
    8,
    'Orbit cap',
    'Everyday',
    399,
    4.6,
    'Navy cotton cap with a stitched planet and an adjustable back strap.',
    [
      (shop: 'Thread Co.', price: 299, minutes: 15),
      (shop: 'Studio Loop', price: 329, minutes: 8),
    ],
  ),
];
List<Product> search(String query, String category, bool cheapest) {
  final q = query.toLowerCase().trim();
  final hits = products
      .where(
        (p) =>
            (category == 'All' || p.category == category) &&
            [
              p.name,
              p.category,
              p.detail,
              ...p.offers.map((o) => o.shop),
            ].any((s) => s.toLowerCase().contains(q)),
      )
      .toList();
  if (cheapest) hits.sort((a, b) => a.price.compareTo(b.price));
  return hits;
}

// The key keeps offers from different shops separate even for the same product.
typedef Json = Map<String, dynamic>;
Product item(String key) => products[int.parse(key.split(':').first)];
Offer offer(String key) => item(key).offers[int.parse(key.split(':').last)];
int stage(int placed, int now) => ((now - placed) ~/ 10000).clamp(0, 3);
List<String> steps(bool delivery) => [
  'Order placed',
  'Being packed',
  delivery ? 'Out for delivery' : 'Ready for pickup',
  delivery ? 'Delivered' : 'Collected',
];
const places = [
  'Student Plaza',
  'Library gate',
  'Hostel gate',
  'Sports complex',
];
String digest(String salt, String pin) =>
    sha256.convert(utf8.encode('$salt:$pin')).toString();
Json account(String name) => {
  'name': name,
  'saved': <int>[],
  'bag': <String, dynamic>{},
  'orders': <Json>[],
};

class Shop extends ChangeNotifier {
  Json accounts = {'guest': account('Guest')};
  String? user;
  File? file;
  bool ready = false, storageWarning = false;
  Future<void> pending = Future.value();
  Json get profile => accounts[user] as Json;
  Json get bag => profile['bag'];
  List get saved => profile['saved'];
  List get orders => profile['orders'];
  int get count => bag.values.fold<int>(0, (n, v) => n + (v as int));
  int get subtotal =>
      bag.keys.fold(0, (n, k) => n + offer(k).price * (bag[k] as int));
  int get savings => bag.keys.fold(
    0,
    (n, k) => n + (item(k).mrp - offer(k).price) * (bag[k] as int),
  );
  int get wait => bag.keys.fold(0, (m, k) => max(m, offer(k).minutes));
  Future<void> restore([File? source]) async {
    try {
      final f =
          source ??
          File('${(await getApplicationSupportDirectory()).path}/shop.json');
      if (await f.exists()) {
        final data = jsonDecode(await f.readAsString()) as Json;
        final loaded = data['accounts'] as Json;
        if (!loaded.containsKey('guest')) throw const FormatException();
        for (final record in loaded.values) {
          if (record['name'] is! String ||
              record['bag'] is! Json ||
              record['orders'] is! List ||
              record['saved'] is! List) {
            throw const FormatException();
          }
          for (final key in (record['bag'] as Json).keys) {
            offer(key);
          }
        }
        accounts = loaded;
        if (accounts.containsKey(data['user'])) user = data['user'];
      }
      file = f;
    } catch (_) {
      storageWarning = true;
    }
    ready = true;
    notifyListeners();
  }

  void changed() {
    notifyListeners();
    final f = file;
    if (f == null) return;
    final snapshot = jsonEncode({'user': user, 'accounts': accounts});
    // Serialize writes. A slow save cannot overwrite a newer basket.
    pending = pending.then((_) async {
      try {
        final tmp = File('${f.path}.tmp');
        await tmp.writeAsString(snapshot, flush: true);
        await tmp.rename(f.path);
      } catch (_) {
        storageWarning = true;
        notifyListeners();
      }
    });
  }

  String? authenticate(String email, String pin, String name, bool create) {
    final id = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(id)) {
      return 'Enter a valid demo email.';
    }
    if (!RegExp(r'^[0-9]{4}$').hasMatch(pin)) {
      return 'Use four digits for your demo PIN.';
    }
    if (create) {
      if (name.trim().isEmpty) return 'Enter a display name.';
      if (accounts.containsKey(id)) {
        return 'This profile exists. Sign in instead.';
      }
      final random = Random.secure();
      final salt = base64Encode(List.generate(16, (_) => random.nextInt(256)));
      accounts[id] = account(name.trim())
        ..addAll({'salt': salt, 'hash': digest(salt, pin)});
    } else {
      final data = accounts[id];
      if (data == null || digest(data['salt'], pin) != data['hash']) {
        return 'Check your email and demo PIN.';
      }
    }
    session(id);
    return null;
  }

  void session(String? id) {
    user = id;
    changed();
  }

  void rename(String name) {
    if (name.trim().isNotEmpty) {
      profile['name'] = name.trim();
      changed();
    }
  }

  void heart(int id) {
    if (!saved.remove(id)) saved.add(id);
    changed();
  }

  void adjust(String key, int delta) {
    final qty = ((bag[key] ?? 0) + delta).clamp(0, 9);
    if (qty == 0) {
      bag.remove(key);
    } else {
      bag[key] = qty;
    }
    changed();
  }

  Json? place(int location) {
    if (bag.isEmpty || location < 0 || location >= places.length) return null;
    final fee = location == 0 ? 0 : 25;
    final order = <String, dynamic>{
      'number': 1001 + orders.length,
      'time': DateTime.now().millisecondsSinceEpoch,
      'place': places[location],
      'fee': fee,
      'total': subtotal + fee,
      'lines': [
        for (final k in bag.keys)
          {
            'name': item(k).name,
            'shop': offer(k).shop,
            'qty': bag[k],
            'price': offer(k).price,
          },
      ],
    };
    orders.insert(0, order);
    bag.clear();
    changed();
    return order;
  }
}
