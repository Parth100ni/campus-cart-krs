part of 'main.dart';

Widget pair(String left, String right, {bool bold = false}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 5),
  child: Row(
    children: [
      Expanded(
        child: Text(
          left,
          style: type(bold ? 18 : 15, bold ? FontWeight.w700 : FontWeight.w400),
        ),
      ),
      Text(right, style: type(bold ? 20 : 15, FontWeight.w700, green)),
    ],
  ),
);
Widget bill(Shop s, [int? fee]) => Container(
  padding: pad,
  decoration: surface(),
  child: Column(
    children: [
      pair('Items', '₹${s.subtotal}'),
      if (fee != null)
        pair(
          fee == 0 ? 'Pickup' : 'Campus delivery',
          fee == 0 ? 'Free' : '₹$fee',
        ),
      const Divider(),
      pair(
        fee == null ? 'Subtotal' : 'Order total',
        '₹${s.subtotal + (fee ?? 0)}',
        bold: true,
      ),
      small,
      Text(
        'You save ₹${s.savings} on listed prices',
        style: type(14, FontWeight.w600, success),
      ),
    ],
  ),
);

class Bag extends StatelessWidget {
  final VoidCallback browse;
  const Bag(this.browse, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<Shop>();
    if (s.user == null) return const SizedBox.shrink();
    return ListView(
      padding: pad,
      children: [
        title('Shopping bag'),
        gap,
        if (s.bag.isEmpty)
          blank(
            Icons.shopping_bag_outlined,
            'Your bag is empty',
            'Find something from a campus shop.',
            action('Browse products', browse),
          )
        else ...[
          for (final k in s.bag.keys)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: surface(),
              child: Row(
                children: [
                  Photo(item(k).id, 78),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item(k).name, style: type(17)),
                        note('${offer(k).shop} · ₹${offer(k).price} each'),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            IconButton(
                              tooltip: s.bag[k] == 1
                                  ? 'Remove item'
                                  : 'Decrease',
                              onPressed: () => s.adjust(k, -1),
                              icon: Icon(
                                s.bag[k] == 1
                                    ? Icons.delete_outline
                                    : Icons.remove_circle_outline,
                              ),
                            ),
                            Text('${s.bag[k]}', style: type(16)),
                            IconButton(
                              tooltip: 'Increase',
                              onPressed: s.bag[k] >= 9
                                  ? null
                                  : () => s.adjust(k, 1),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                            Text(
                              '₹${s.bag[k] * offer(k).price}',
                              style: type(16),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          bill(s),
          gap,
          note('Pickup is free. Delivery adds ₹25 per order.'),
          gap,
          action('Review checkout', () => openPage(context, const Checkout())),
          TextButton(onPressed: browse, child: const Text('Keep shopping')),
        ],
      ],
    );
  }
}

class Checkout extends StatefulWidget {
  const Checkout({super.key});
  @override
  State<Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends State<Checkout> {
  int location = 0;
  bool busy = false;
  Future<void> confirm(Shop s) async {
    if (busy || s.bag.isEmpty) return;
    setState(() => busy = true);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Place demo order?'),
        content: Text(
          '₹${s.subtotal + (location == 0 ? 0 : 25)} at ${places[location]}. No payment or real order will be sent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Go back'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (ok != true) {
      setState(() => busy = false);
      return;
    }
    final order = s.place(location);
    if (order == null) {
      Navigator.pop(context);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => Tracking(order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Shop>();
    final delivery = location != 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: limited(
        ListView(
          padding: pad,
          children: [
            title('How will you get it?'),
            gap,
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Pickup')),
                ButtonSegment(value: true, label: Text('Delivery')),
              ],
              selected: {delivery},
              onSelectionChanged: (v) =>
                  setState(() => location = v.first ? 1 : 0),
            ),
            gap,
            if (delivery)
              DropdownButtonFormField<int>(
                initialValue: location,
                decoration: const InputDecoration(labelText: 'Campus drop-off'),
                items: [
                  for (int i = 1; i < places.length; i++)
                    DropdownMenuItem(value: i, child: Text(places[i])),
                ],
                onChanged: (i) => setState(() => location = i!),
              )
            else
              Text('Student Plaza', style: type(18)),
            small,
            note('Estimated time · ${s.wait + (delivery ? 10 : 0)} min'),
            gap,
            for (final k in s.bag.keys)
              pair(
                '${s.bag[k]} × ${item(k).name} · ${offer(k).shop}',
                '₹${s.bag[k] * offer(k).price}',
              ),
            gap,
            bill(s, delivery ? 25 : 0),
            gap,
            Text('Pay on receipt · Simulation', style: type(16)),
            small,
            note(
              'This demo never collects bank or card details. Nothing will be charged.',
            ),
            gap,
            action(
              'Place demo order',
              busy || s.bag.isEmpty ? null : () => confirm(s),
            ),
          ],
        ),
      ),
    );
  }
}

class Profile extends StatelessWidget {
  const Profile({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<Shop>();
    if (s.user == null) return const SizedBox.shrink();
    final name = s.profile['name'] as String;
    return ListView(
      padding: pad,
      children: [
        title('Your profile'),
        gap,
        Container(
          padding: pad,
          decoration: surface(green),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.account_circle_outlined,
                size: 44,
                color: yellow,
              ),
              small,
              Text(name, style: type(25, FontWeight.w700, Colors.white)),
              small,
              Text(
                s.user == 'guest' ? 'Guest on this device' : s.user!,
                style: type(14, FontWeight.w400, Colors.white),
              ),
            ],
          ),
        ),
        gap,
        ListTile(
          leading: const Icon(Icons.edit_outlined),
          title: const Text('Edit display name'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            String edit = name;
            final value = await showDialog<String>(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('Display name'),
                content: TextFormField(
                  initialValue: name,
                  maxLength: 30,
                  onChanged: (v) => edit = v,
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(c),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () {
                      if (edit.trim().isNotEmpty) Navigator.pop(c, edit);
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            );
            if (value != null) s.rename(value);
          },
        ),
        ListTile(
          leading: const Icon(Icons.receipt_long_outlined),
          title: const Text('Order history'),
          trailing: Text('${s.orders.length}'),
          onTap: () => openPage(context, const History()),
        ),
        const Divider(),
        gap,
        note(
          'Campus Cart is an offline student project. Sellers, ratings and orders are fictional. Demo profiles stay on this device. Anyone can reopen the shared guest profile.',
        ),
        gap,
        OutlinedButton(
          onPressed: () => s.session(null),
          child: const Text('Sign out'),
        ),
      ],
    );
  }
}

String dateOf(Json order) {
  final d = DateTime.fromMillisecondsSinceEpoch(order['time']);
  return '${d.day}/${d.month}/${d.year}  ·  ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

class History extends StatelessWidget {
  const History({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<Shop>();
    return Scaffold(
      appBar: AppBar(title: const Text('Order history')),
      body: limited(
        ListView(
          padding: pad,
          children: [
            if (s.orders.isEmpty)
              blank(
                Icons.receipt_long_outlined,
                'No orders yet',
                'Your demo receipts will appear here.',
              ),
            for (final Json o in s.orders)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: pad,
                    title: Text(
                      'Order #${o['number']}  ·  ₹${o['total']}',
                      style: type(17),
                    ),
                    subtitle: Text('${dateOf(o)}\n${o['place']}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => openPage(context, Tracking(o)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class Tracking extends StatefulWidget {
  final Json order;
  const Tracking(this.order, {super.key});
  @override
  State<Tracking> createState() => _TrackingState();
}

class _TrackingState extends State<Tracking> {
  Timer? timer;
  int get current =>
      stage(widget.order['time'], DateTime.now().millisecondsSinceEpoch);
  @override
  void initState() {
    super.initState();
    if (current < 3) {
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (current == 3) t.cancel();
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    final labels = steps(o['fee'] > 0);
    final now = current;
    return Scaffold(
      appBar: AppBar(title: Text('Order #${o['number']}')),
      body: limited(
        ListView(
          padding: pad,
          children: [
            Container(
              decoration: surface(green),
              padding: pad,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DEMO ORDER  /  ${o['place']}'.toUpperCase(),
                    style: type(12, FontWeight.w700, yellow),
                  ),
                  small,
                  Text(
                    labels[now],
                    style: type(28, FontWeight.w800, Colors.white),
                  ),
                  gap,
                  LinearProgressIndicator(
                    value: (now + 1) / 4,
                    color: yellow,
                    backgroundColor: Colors.white24,
                    borderRadius: BorderRadius.circular(8),
                    minHeight: 7,
                  ),
                ],
              ),
            ),
            gap,
            note(
              'Simulated progress advances every 10 seconds. No seller has been contacted.',
            ),
            small,
            for (final (i, label) in labels.indexed)
              ListTile(
                dense: true,
                leading: Icon(
                  i <= now ? Icons.check_circle : Icons.circle_outlined,
                  color: i <= now ? success : muted,
                ),
                title: Text(
                  label,
                  style: type(
                    16,
                    i == now ? FontWeight.w800 : FontWeight.w400,
                    i <= now ? green : muted,
                  ),
                ),
              ),
            const Divider(),
            small,
            note(dateOf(o)),
            small,
            for (final line in o['lines'])
              pair(
                '${line['qty']} × ${line['name']} · ${line['shop']}',
                '₹${line['price'] * line['qty']}',
              ),
            pair('Fulfilment', o['fee'] == 0 ? 'Free' : '₹25'),
            pair('Total', '₹${o['total']}', bold: true),
            gap,
            action(
              'Back to shop',
              () => Navigator.popUntil(context, (route) => route.isFirst),
            ),
          ],
        ),
      ),
    );
  }
}
