part of 'main.dart';

class Market extends StatefulWidget {
  final bool savedOnly;
  const Market({super.key, this.savedOnly = false});
  @override
  State<Market> createState() => _MarketState();
}

class _MarketState extends State<Market> {
  String category = 'All';
  bool cheapest = false;
  final field = TextEditingController();
  @override
  void dispose() {
    field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Shop>();
    if (s.user == null) return const SizedBox.shrink();
    final saved = widget.savedOnly;
    final list = saved
        ? products.where((p) => s.saved.contains(p.id)).toList()
        : search(field.text, category, cheapest);
    final plain = category == 'All' && field.text.isEmpty && !cheapest;
    return ListView(
      padding: pad,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (saved) ...[
          title('Saved items'),
          small,
          note('Your favourites, all in one place.'),
        ] else ...[
          Row(
            children: [
              const Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Brand(),
                ),
              ),
              TextButton.icon(
                onPressed: () => openPage(context, const History()),
                icon: const Icon(Icons.receipt_long_outlined, size: 19),
                label: const Text('Orders'),
              ),
            ],
          ),
          gap,
          TextField(
            controller: field,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search products or shops',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: field.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () => setState(field.clear),
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          gap,
          if (plain) ...[
            Material(
              color: green,
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => openPage(context, Detail(products[2])),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: LayoutBuilder(
                    builder: (_, box) => Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'STUDIO LOOP',
                                style: type(12, FontWeight.w800, yellow),
                              ),
                              small,
                              Text(
                                'Bloom tote',
                                style: type(26, FontWeight.w800, Colors.white),
                              ),
                              small,
                              Text(
                                'Shop for ₹249  →',
                                style: type(15, FontWeight.w700, Colors.white),
                              ),
                            ],
                          ),
                        ),
                        Photo(2, box.maxWidth * .38),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            small,
          ],
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final c in ['All', 'Study', 'Café', 'Everyday'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      showCheckmark: false,
                      selectedColor: green,
                      backgroundColor: Colors.white,
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      label: Text(
                        c,
                        style: type(
                          14,
                          FontWeight.w600,
                          category == c ? Colors.white : green,
                        ),
                      ),
                      selected: category == c,
                      onSelected: (_) => setState(() => category = c),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  plain ? 'Campus picks' : '${list.length} results',
                  style: type(20),
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(() => cheapest = !cheapest),
                icon: Icon(cheapest ? Icons.check : Icons.swap_vert, size: 18),
                label: const Text('Price: low first'),
              ),
            ],
          ),
        ],
        small,
        if (list.isEmpty)
          saved
              ? blank(
                  Icons.favorite_border,
                  'Nothing saved yet',
                  'Tap a heart on Home to save an item.',
                )
              : blank(
                  Icons.search_off,
                  'No matches',
                  'Try another shop or clear your filters.',
                  action(
                    'Clear filters',
                    () => setState(() {
                      field.clear();
                      category = 'All';
                      cheapest = false;
                    }),
                  ),
                ),
        LayoutBuilder(
          builder: (context, b) {
            final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
            final columns = (b.maxWidth / ((scale > 1.25 ? 220 : 136)))
                .floor()
                .clamp(1, 4);
            final width = (b.maxWidth - 12 * (columns - 1)) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 16,
              children: [
                for (final p in list)
                  SizedBox(width: width, child: ProductCard(p, width)),
              ],
            );
          },
        ),
      ],
    );
  }
}

class Heart extends StatelessWidget {
  final int id;
  const Heart(this.id, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<Shop>();
    final on = s.user != null && s.saved.contains(id);
    return IconButton.filledTonal(
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: on ? error : ink,
      ),
      tooltip: on ? 'Remove from saved' : 'Save item',
      icon: Icon(on ? Icons.favorite : Icons.favorite_border, size: 21),
      onPressed: () => s.heart(id),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product p;
  final double width;
  const ProductCard(this.p, this.width, {super.key});
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => openPage(context, Detail(p)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Photo(p.id, width, radius: 0),
              Positioned(top: 4, right: 4, child: Heart(p.id)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: type(16)),
                const SizedBox(height: 4),
                note(p.offers.first.shop),
                small,
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      '₹${p.price}',
                      style: type(19, FontWeight.w800, green),
                    ),
                    Text(
                      '₹${p.mrp}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: muted,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    Text(
                      '★ ${p.rating}',
                      style: type(12, FontWeight.w600, amber),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class Detail extends StatefulWidget {
  final Product product;
  const Detail(this.product, {super.key});
  @override
  State<Detail> createState() => _DetailState();
}

class _DetailState extends State<Detail> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final s = context.watch<Shop>();
    final selected = p.offers[index];
    final key = '${p.id}:$index';
    final qty = s.bag[key] ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product details'),
        actions: [Heart(p.id), const SizedBox(width: 12)],
      ),
      body: limited(
        ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Center(
              child: Photo(
                p.id,
                (MediaQuery.sizeOf(context).width * .62).clamp(140, 295),
                radius: 24,
              ),
            ),
            gap,
            Row(
              children: [
                Expanded(child: title(p.name)),
                Text('★ ${p.rating}', style: type(16, FontWeight.w700, amber)),
              ],
            ),
            small,
            note(p.detail),
            gap,
            Text('Compare sellers', style: type(19)),
            small,
            for (final (i, o) in p.offers.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: index == i ? mint : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    onTap: () => setState(() => index = i),
                    leading: Icon(
                      index == i ? Icons.check_circle : Icons.circle_outlined,
                      color: green,
                    ),
                    title: Text(o.shop, style: type(16)),
                    subtitle: Text('Ready in ${o.minutes} min'),
                    trailing: Text('₹${o.price}', style: type(18)),
                  ),
                ),
              ),
            Text(
              'Save ₹${p.mrp - selected.price} on MRP ₹${p.mrp}',
              style: type(14, FontWeight.w700, success),
            ),
            small,
            note(
              'Free pickup at Student Plaza. Campus delivery adds ₹25 and about 10 minutes.',
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: action(
            qty >= 9
                ? 'Limit reached · 9 per offer'
                : 'Add to bag  ·  ₹${selected.price}',
            qty >= 9
                ? null
                : () {
                    s.adjust(key, 1);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context)
                      ..clearSnackBars()
                      ..showSnackBar(
                        SnackBar(
                          content: Text('${p.name} added to bag'),
                          duration: const Duration(milliseconds: 1100),
                        ),
                      );
                  },
          ),
        ),
      ),
    );
  }
}
