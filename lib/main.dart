import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'store.dart';
part 'market.dart';
part 'orders.dart';

const green = Color(0xff123f35),
    yellow = Color(0xfff9d76a),
    paper = Color(0xfff8f9f5),
    ink = Color(0xff182e29),
    muted = Color(0xff576962),
    mint = Color(0xffe1efe4),
    success = Color(0xff20734d),
    amber = Color(0xff935600),
    error = Color(0xffb3261e);
const gap = SizedBox(height: 16), small = SizedBox(height: 8);
const pad = EdgeInsets.all(20);
TextStyle type(
  double size, [
  FontWeight weight = FontWeight.w700,
  Color color = ink,
]) => TextStyle(
  fontSize: size,
  fontWeight: weight,
  color: color,
  letterSpacing: size >= 24 ? -0.7 : 0,
  height: 1.24,
);
Text title(String text) => Text(text, style: type(26));
Text note(String text) => Text(text, style: type(14, FontWeight.w400, muted));
BoxDecoration surface([Color color = Colors.white, double radius = 20]) =>
    BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius));
void openPage(BuildContext context, Widget page) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
Widget limited(Widget child) => Align(
  alignment: Alignment.topCenter,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: child,
  ),
);
Widget action(String label, VoidCallback? tap) => FilledButton(
  onPressed: tap,
  child: Text(label, textAlign: TextAlign.center),
);
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(CampusCart(Shop()..restore()));
}

class CampusCart extends StatelessWidget {
  final Shop shop;
  const CampusCart(this.shop, {super.key});
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: shop,
    child: MaterialApp(
      title: 'Campus Cart',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          primary: green,
          secondary: yellow,
          surface: paper,
          error: error,
          onSecondary: ink,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: paper,
          scrolledUnderElevation: 0,
          centerTitle: false,
          foregroundColor: ink,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 54),
            textStyle: type(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: mint),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xffd6e1da)),
          ),
        ),
      ),
      home: Consumer<Shop>(
        builder: (context, s, _) => !s.ready
            ? const Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Brand(),
                      gap,
                      CircularProgressIndicator(),
                      gap,
                      Text('Opening your shop…'),
                    ],
                  ),
                ),
              )
            : s.user == null
            ? const SignIn()
            : const Home(),
      ),
    ),
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 42,
        height: 42,
        decoration: surface(green, 14),
        child: const Icon(Icons.local_mall_rounded, color: yellow, size: 26),
      ),
      const SizedBox(width: 10),
      Text('Campus Cart', style: type(25, FontWeight.w900, green)),
    ],
  );
}

// The image is a 3 by 3 atlas. Alignment chooses one tile without network requests.
class Photo extends StatelessWidget {
  final int id;
  final double size, radius;
  const Photo(this.id, this.size, {super.key, this.radius = 16});
  @override
  Widget build(BuildContext context) => Semantics(
    label: products[id].name,
    image: true,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox.square(
        dimension: size,
        child: OverflowBox(
          minWidth: size * 3,
          maxWidth: size * 3,
          minHeight: size * 3,
          maxHeight: size * 3,
          alignment: Alignment((id % 3) - 1.0, (id ~/ 3) - 1.0),
          child: Image.asset(
            'assets/catalog.png',
            excludeFromSemantics: true,
            fit: BoxFit.fill,
          ),
        ),
      ),
    ),
  );
}

class SignIn extends StatefulWidget {
  const SignIn({super.key});
  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  bool create = false, hidden = true;
  String name = '', email = '', pin = '';
  String? message;
  @override
  Widget build(BuildContext context) {
    final shop = context.read<Shop>();
    return Scaffold(
      body: SafeArea(
        child: limited(
          ListView(
            padding: pad,
            children: [
              const Brand(),
              gap,
              Container(
                padding: pad,
                decoration: surface(green),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'From campus,\nfor campus.',
                      style: type(32, FontWeight.w800, Colors.white),
                    ),
                    gap,
                    LayoutBuilder(
                      builder: (_, box) => Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (final i in [2, 0, 1])
                            Photo(i, (box.maxWidth - 16) / 3),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              gap,
              title(create ? 'Create a demo profile' : 'Welcome back'),
              small,
              note('Offline demo only. Use a made-up email and PIN.'),
              gap,
              if (create) ...[
                TextField(
                  key: const ValueKey('name'),
                  maxLength: 30,
                  onChanged: (v) => name = v,
                  decoration: const InputDecoration(
                    labelText: 'Display name',
                    counterText: '',
                  ),
                ),
                small,
              ],
              TextField(
                key: const ValueKey('email'),
                autocorrect: false,
                keyboardType: TextInputType.emailAddress,
                onChanged: (v) => email = v,
                decoration: const InputDecoration(
                  labelText: 'Demo email',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
              ),
              small,
              TextField(
                key: const ValueKey('pin'),
                onChanged: (v) => pin = v,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: 4,
                obscureText: hidden,
                decoration: InputDecoration(
                  labelText: '4-digit demo PIN',
                  counterText: '',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: hidden ? 'Show PIN' : 'Hide PIN',
                    onPressed: () => setState(() => hidden = !hidden),
                    icon: Icon(
                      hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              if (message != null) ...[
                small,
                Text(message!, style: type(14, FontWeight.w600, error)),
              ],
              gap,
              action(create ? 'Create profile' : 'Sign in', () {
                final result = shop.authenticate(email, pin, name, create);
                if (result != null) setState(() => message = result);
              }),
              TextButton(
                onPressed: () => setState(() {
                  create = !create;
                  message = null;
                }),
                child: Text(
                  create
                      ? 'Already registered? Sign in'
                      : 'Create a demo profile',
                ),
              ),
              OutlinedButton(
                onPressed: () => shop.session('guest'),
                child: const Text('Explore as guest'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;
  void select(int i) {
    FocusScope.of(context).unfocus();
    setState(() => tab = i);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Shop>();
    if (s.user == null) return const SizedBox.shrink();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (s.storageWarning)
              const MaterialBanner(
                content: Text(
                  'Storage unavailable. Changes may last only this session.',
                ),
                actions: [Icon(Icons.warning_amber, color: amber)],
              ),
            Expanded(
              child: limited(
                IndexedStack(
                  index: tab,
                  children: [
                    const Market(),
                    const Market(savedOnly: true),
                    Bag(() => select(0)),
                    const Profile(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: select,
        backgroundColor: Colors.white,
        indicatorColor: yellow,
        height: 72,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: s.count > 0,
              label: Text('${s.count}'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            label: 'Bag',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

Widget blank(IconData icon, String heading, String detail, [Widget? button]) =>
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 44),
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: mint,
            child: Icon(icon, color: green, size: 36),
          ),
          gap,
          Text(heading, style: type(21), textAlign: TextAlign.center),
          small,
          Text(
            detail,
            style: type(15, FontWeight.w400, muted),
            textAlign: TextAlign.center,
          ),
          gap,
          ?button,
        ],
      ),
    );
