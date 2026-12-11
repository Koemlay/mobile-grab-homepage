import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

void main() => runApp(const GrabCloneApp());

// ───────────────────────── Colors ─────────────────────────
class AppColors {
  static const green = Color(0xFF00B14F);
  static const headerTop = Color(0xFF064E2B);
  static const headerBottom = Color(0xFF0A6B3D);
  static const grey = Color(0xFF6B6B6B);
  static const border = Color(0xFFE2E2E2);
  static const text = Color(0xFF1F1F1F);
  static const orange = Color(0xFFF58220);
  static const red = Color(0xFFE53935);
}

// ───────────────────────── App ─────────────────────────
class GrabCloneApp extends StatelessWidget {
  const GrabCloneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Grab Clone',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColors.green,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const HomeScreen(),
    );
  }
}

// ───────────────────────── Home Screen ─────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final _scroll = ScrollController();
  bool _barsVisible = true; // header + bottom nav

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Scroll down -> hide the bars, scroll up -> show them again
  void _onScroll() {
    final direction = _scroll.position.userScrollDirection;
    final offset = _scroll.offset;
    if (direction == ScrollDirection.reverse && offset > 40 && _barsVisible) {
      setState(() => _barsVisible = false);
    } else if ((direction == ScrollDirection.forward || offset <= 0) &&
        !_barsVisible) {
      setState(() => _barsVisible = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Stack(
          children: [
            Column(
              children: [
                _Header(visible: _barsVisible),
                Expanded(
                  child: ListView(
                    controller: _scroll,
                    padding: EdgeInsets.zero,
                    children: const [
                      _ServicesGrid(),
                      SizedBox(height: 14),
                      _QuickActions(),
                      SizedBox(height: 22),
                      _SectionTitle('Request Now'),
                      SizedBox(height: 12),
                      _PromoBanners(),
                      SizedBox(height: 20),
                      _PlacesRow(places: _adPlaces),
                      SizedBox(height: 22),
                      _SectionTitle('Popular near you'),
                      SizedBox(height: 12),
                      _PlacesRow(places: _foodPlaces),
                      SizedBox(height: 22),
                      _SectionTitle('Stores & Mart'),
                      SizedBox(height: 12),
                      _PlacesRow(places: _storePlaces),
                      SizedBox(height: 90),
                    ],
                  ),
                ),
              ],
            ),
            // Floating shopping-bag button
            const Positioned(
              right: 14,
              bottom: 14,
              child: _FloatingBag(),
            ),
          ],
        ),
        bottomNavigationBar: ClipRect(
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            heightFactor: _barsVisible ? 1 : 0,
            child: _BottomNav(
              index: _tab,
              onTap: (i) => setState(() => _tab = i),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── Header ─────────────────────────
class _Header extends StatelessWidget {
  final bool visible;
  const _Header({required this.visible});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.headerTop, AppColors.headerBottom],
        ),
      ),
      child: Column(
        children: [
          // Status bar area stays green even when the header is hidden
          SizedBox(height: top),
          ClipRect(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              heightFactor: visible ? 1 : 0,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Row(
                  children: [
          // Scan button
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0x26FFFFFF),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.qr_code_scanner, color: Colors.white),
          ),
          const SizedBox(width: 10),
          // Search bar
          Expanded(
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search, color: Color(0xFF444444)),
                  SizedBox(width: 8),
                  Text(
                    'Search places',
                    style: TextStyle(fontSize: 16, color: Color(0xFF9A9A9A)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          // GrabRewards coin
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFD54F), Color(0xFFFFA000)],
              ),
            ),
            child: const Text(
              'G',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Profile avatar (placeholder for the photo)
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFF8D6E63),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, color: Colors.white),
          ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Services Grid ─────────────────────────
class _Service {
  final String label;
  final String emoji;
  final bool isNham;
  const _Service(this.label, this.emoji, {this.isNham = false});
}

// Order matches the homework screenshot
const _services = <_Service>[
  // Row 1
  _Service('Food', '🍳'),
  _Service('Express', '📦'),
  _Service('Mart', '🛒'),
  _Service('Nham24', '', isNham: true),
  _Service('Car', '🚗'),
  _Service('Bike', '🏍️'),
  // Row 2
  _Service('Transport', '🛺'),
  _Service('Mall', '🛍️'),
  _Service('GoNow', '📍'),
  _Service('Ride later', '📅'),
  _Service('TukTuk', '🛺'),
  _Service('Maps', '🗺️'),
];

class _ServicesGrid extends StatefulWidget {
  const _ServicesGrid();

  @override
  State<_ServicesGrid> createState() => _ServicesGridState();
}

class _ServicesGridState extends State<_ServicesGrid> {
  final _controller = ScrollController();
  bool _secondPage = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final second = _controller.offset > 20;
      if (second != _secondPage) setState(() => _secondPage = second);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 5.5 columns visible, so the 6th column is cut off like the real app
    final colWidth = MediaQuery.of(context).size.width / 5.5;

    return Column(
      children: [
        const SizedBox(height: 16),
        SizedBox(
          height: 156,
          child: SingleChildScrollView(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int c = 0; c < 6; c++)
                  SizedBox(
                    width: colWidth,
                    child: Column(
                      children: [
                        _ServiceTile(_services[c]),
                        const SizedBox(height: 14),
                        _ServiceTile(_services[6 + c]),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        // Page indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: _secondPage ? 6 : 26,
              height: 5,
              decoration: BoxDecoration(
                color: _secondPage ? const Color(0xFFBDBDBD) : AppColors.text,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 5),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: _secondPage ? 26 : 6,
              height: 5,
              decoration: BoxDecoration(
                color: _secondPage ? AppColors.text : const Color(0xFFBDBDBD),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final _Service service;
  const _ServiceTile(this.service);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 46,
          child: Center(
            child: service.isNham
                ? Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1DD3C4),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.restaurant,
                        color: Colors.white, size: 22),
                  )
                : Text(service.emoji, style: const TextStyle(fontSize: 32)),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          service.label,
          maxLines: 1,
          style: const TextStyle(fontSize: 12.5, color: AppColors.text),
        ),
      ],
    );
  }
}

// ───────────────────────── View ABA PAY / Schedule ─────────────────────────
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _ActionCard(
              label: 'View',
              value: 'ABA PAY',
              trailing: _AbaLogo(),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: _ActionCard(
              label: 'Schedule',
              value: 'Ride to airport',
              trailing: Icon(Icons.calendar_month,
                  color: AppColors.green, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}

class _AbaLogo extends StatelessWidget {
  const _AbaLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFF005E7B),
        shape: BoxShape.circle,
      ),
      child: const Text(
        'ABA',
        style: TextStyle(
          fontSize: 8,
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String label;
  final String value;
  final Widget trailing;

  const _ActionCard({
    required this.label,
    required this.value,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.grey)),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          trailing,
        ],
      ),
    );
  }
}

// ───────────────────────── Section Title ─────────────────────────
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(width: 8),
          Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: Color(0xFFBDBDBD),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.chevron_right,
                color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Promo Banners ─────────────────────────
class _PromoBanners extends StatelessWidget {
  const _PromoBanners();

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width * 0.825;
    final h = w * 0.5;

    return SizedBox(
      height: h + 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          SizedBox(
            width: w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LockerBanner(width: w, height: h),
                const SizedBox(height: 10),
                const Text(
                  'Get a free GrabFood Locker at your building',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SecondBanner(width: w, height: h),
                const SizedBox(height: 10),
                const Text(
                  'Only 22,500 KHR Arena Central specials',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LockerBanner extends StatelessWidget {
  final double width;
  final double height;
  const _LockerBanner({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: width,
        height: height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0B5B34), Color(0xFF14884F)],
          ),
        ),
        child: const Stack(
          children: [
            Positioned(
              left: 16,
              top: 14,
              child: Text(
                'Install\nGrabFood Locker\nFor Free',
                style: TextStyle(
                  fontSize: 20,
                  height: 1.15,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
            Positioned(
              right: 14,
              top: 30,
              child: Text('🏢', style: TextStyle(fontSize: 76)),
            ),
            Positioned(
              right: 8,
              bottom: 6,
              child: Text('📦', style: TextStyle(fontSize: 30)),
            ),
            Positioned(
              left: 16,
              bottom: 8,
              child: Text(
                'GrabFood',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SecondBanner extends StatelessWidget {
  final double width;
  final double height;
  const _SecondBanner({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: width,
        height: height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFCDEFE8), Color(0xFF8FD9CF)],
          ),
        ),
        child: const Stack(
          children: [
            Positioned(
              left: 16,
              top: 44,
              child: Text(
                '22,500៛',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  color: AppColors.green,
                ),
              ),
            ),
            Positioned(
              right: 16,
              top: 26,
              child: Text('🍔', style: TextStyle(fontSize: 64)),
            ),
            Positioned(
              left: 16,
              bottom: 8,
              child: Text(
                'GrabFood',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── Restaurants ─────────────────────────
class _Place {
  final String name;
  final String tags;
  final String promo;
  final String emoji;
  final Color bg;
  final bool isAd;
  final Widget? logo; // custom logo, otherwise the emoji is used

  const _Place({
    required this.name,
    required this.tags,
    required this.promo,
    this.emoji = '🍽️',
    this.bg = Colors.white,
    this.isAd = false,
    this.logo,
  });
}

// Row 1: sponsored / promo cards
const _adPlaces = <_Place>[
  _Place(
    name: 'Best Seafood In Town',
    tags: 'Seafood • Khmer',
    promo: 'Up to 50% off',
    isAd: true,
    logo: _SeafoodLogo(),
  ),
  _Place(
    name: 'Fresh Juice & Drinks',
    tags: 'Beverages • Healthy',
    promo: 'Free delivery',
    emoji: '🥤',
    bg: Color(0xFFD7EDB5),
  ),
  _Place(
    name: 'Burger House',
    tags: 'Burgers • Fast Food',
    promo: 'Buy 1 get 1',
    emoji: '🍔',
    bg: Color(0xFFFFE9C7),
  ),
  _Place(
    name: 'Pizza Corner',
    tags: 'Pizza • Italian',
    promo: 'Up to 40% off',
    emoji: '🍕',
    bg: Color(0xFFFFD9D2),
    isAd: true,
  ),
];

// Row 2: food
const _foodPlaces = <_Place>[
  _Place(
    name: 'Khmer Kitchen',
    tags: 'Khmer • Rice',
    promo: 'Free delivery',
    emoji: '🍛',
    bg: Color(0xFFFFF0C2),
  ),
  _Place(
    name: 'Bubble Tea Club',
    tags: 'Milk Tea • Drinks',
    promo: '20% off',
    emoji: '🧋',
    bg: Color(0xFFF3E1D3),
  ),
  _Place(
    name: 'Noodle House',
    tags: 'Noodles • Soup',
    promo: 'Up to 30% off',
    emoji: '🍜',
    bg: Color(0xFFFFE0D0),
  ),
  _Place(
    name: 'Café Phnom Penh',
    tags: 'Coffee • Bakery',
    promo: 'Free delivery',
    emoji: '☕',
    bg: Color(0xFFE8DACB),
  ),
  _Place(
    name: 'Grill & BBQ',
    tags: 'Chicken • Grill',
    promo: '15% off',
    emoji: '🍗',
    bg: Color(0xFFFFE3C2),
  ),
];

// Row 3: stores
const _storePlaces = <_Place>[
  _Place(
    name: 'Fresh Mart',
    tags: 'Grocery • Daily needs',
    promo: 'Free delivery',
    emoji: '🛒',
    bg: Color(0xFFD9F2E3),
  ),
  _Place(
    name: 'Golden Bakery',
    tags: 'Bakery • Bread',
    promo: '15% off',
    emoji: '🥐',
    bg: Color(0xFFFFEFD0),
  ),
  _Place(
    name: 'Green Fruits',
    tags: 'Fruit • Vegetables',
    promo: 'Up to 20% off',
    emoji: '🍎',
    bg: Color(0xFFDDF3D0),
  ),
  _Place(
    name: 'Pharmacy Plus',
    tags: 'Health • Pharmacy',
    promo: 'Fast delivery',
    emoji: '💊',
    bg: Color(0xFFD6ECF8),
  ),
  _Place(
    name: 'Flower Corner',
    tags: 'Flowers • Gifts',
    promo: '10% off',
    emoji: '💐',
    bg: Color(0xFFFBDDE8),
  ),
];

class _PlacesRow extends StatelessWidget {
  final List<_Place> places;
  const _PlacesRow({required this.places});

  @override
  Widget build(BuildContext context) {
    final cw = MediaQuery.of(context).size.width * 0.45;

    return SizedBox(
      height: cw + 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 16),
        children: [
          for (final p in places)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _RestaurantCard(
                width: cw,
                isAd: p.isAd,
                background: p.bg,
                logo: p.logo ??
                    Text(p.emoji, style: const TextStyle(fontSize: 80)),
                name: p.name,
                tags: p.tags,
                promo: p.promo,
              ),
            ),
        ],
      ),
    );
  }
}

class _RestaurantCard extends StatelessWidget {
  final double width;
  final bool isAd;
  final Color background;
  final Widget logo;
  final String name;
  final String tags;
  final String promo;

  const _RestaurantCard({
    required this.width,
    required this.isAd,
    required this.background,
    required this.logo,
    required this.name,
    required this.tags,
    required this.promo,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: width,
            height: width,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                children: [
                  Center(child: logo),
                  if (isAd)
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3A3A3A),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Ad',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    left: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: const BoxDecoration(
                        color: AppColors.orange,
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(10),
                        ),
                      ),
                      child: Text(
                        promo,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            tags,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.grey),
          ),
        ],
      ),
    );
  }
}

class _SeafoodLogo extends StatelessWidget {
  const _SeafoodLogo();

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF1B2A49);
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('👑', style: TextStyle(fontSize: 14)),
        Text(
          'Best',
          style: TextStyle(
            fontSize: 38,
            height: 1,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            fontFamily: 'serif',
            color: navy,
          ),
        ),
        Text(
          'seafood',
          style: TextStyle(
            fontSize: 26,
            height: 1,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            fontFamily: 'serif',
            color: navy,
          ),
        ),
        Text(
          'IN TOWN',
          style: TextStyle(fontSize: 8, letterSpacing: 2, color: navy),
        ),
        SizedBox(height: 2),
        Text('🦀', style: TextStyle(fontSize: 24)),
      ],
    );
  }
}

// ───────────────────────── Floating Bag Button ─────────────────────────
class _FloatingBag extends StatelessWidget {
  const _FloatingBag();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(Icons.shopping_bag_outlined,
              color: AppColors.text, size: 26),
        ),
        Positioned(
          right: -2,
          top: -2,
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: AppColors.red,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Bottom Navigation ─────────────────────────
class _NavItem {
  final String label;
  final IconData icon;
  final bool dot;
  final int badge;
  const _NavItem(this.label, this.icon, {this.dot = false, this.badge = 0});
}

class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.index, required this.onTap});

  static const _items = <_NavItem>[
    _NavItem('Home', Icons.home_rounded),
    _NavItem('Moments', Icons.explore_outlined, dot: true),
    _NavItem('Payment', Icons.account_balance_wallet_outlined),
    _NavItem('Activity', Icons.receipt_long_outlined),
    _NavItem('Messages', Icons.chat_outlined, badge: 2),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              for (int i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: _NavButton(
                      item: _items[i],
                      selected: i == index,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final _NavItem item;
  final bool selected;
  const _NavButton({required this.item, required this.selected});

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.green : const Color(0xFF6B6B6B);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(item.icon, color: color, size: 28),
            if (item.dot)
              Positioned(
                right: -1,
                top: -1,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            if (item.badge > 0)
              Positioned(
                right: -8,
                top: -6,
                child: Container(
                  width: 16,
                  height: 16,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${item.badge}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          item.label,
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
