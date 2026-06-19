import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:byd_properties/features/auth/providers/auth_provider.dart';
import 'package:byd_properties/features/home/providers/properties_provider.dart';
import 'package:byd_properties/features/home/presentation/widgets/property_card.dart';
import 'package:byd_properties/main.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with SingleTickerProviderStateMixin {
  int _currentSlide = 0;
  Timer? _slideTimer;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.4, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  void _startSlideTimer(int count) {
    _slideTimer?.cancel();
    if (count <= 1) return;
    _slideTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) setState(() => _currentSlide = (_currentSlide + 1) % count);
    });
  }

  @override
  void dispose() {
    _slideTimer?.cancel();
    _pulseCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        controller: _scrollCtrl,
        slivers: [
          SliverToBoxAdapter(child: _buildHero()),
          SliverToBoxAdapter(child: _buildStatsBar()),
          SliverToBoxAdapter(child: _buildServicesSection()),
          SliverToBoxAdapter(child: _buildFeaturedProperties()),
          SliverToBoxAdapter(child: _buildWhyByd()),
          SliverToBoxAdapter(child: _buildCta()),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  // ── SECTION 1: Hero ─────────────────────────────────────────────────────
  Widget _buildHero() {
    final featured = ref.watch(featuredPropertiesProvider);

    return Container(
      color: kNavyDark,
      child: Stack(
        children: [
          // Glow blobs
          Positioned(top: -60, right: -60,
            child: AnimatedBuilder(animation: _pulseAnim, builder: (_, __) =>
              Container(width: 300, height: 300,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  boxShadow: [BoxShadow(
                    color: kGold.withOpacity(0.12 * _pulseAnim.value),
                    blurRadius: 120, spreadRadius: 40)]))),
          ),
          // Dot grid
          Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Top row: logo + profile
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset('assets/images/logo.png', height: 40, fit: BoxFit.contain),
                  GestureDetector(
                    onTap: () => _showProfileMenu(context),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: kGold, width: 1.5),
                        color: kNavyLight,
                      ),
                      child: const Icon(Icons.person_outline, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: kGold.withOpacity(0.1),
                  border: Border.all(color: kGold.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  AnimatedBuilder(animation: _pulseAnim, builder: (_, __) =>
                    Container(width: 7, height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: kGold.withOpacity(_pulseAnim.value)))),
                  const SizedBox(width: 7),
                  Text('Established 2010 · Kigali, Rwanda',
                    style: GoogleFonts.inter(color: kGold, fontSize: 9,
                      fontWeight: FontWeight.w800, letterSpacing: 1.8)),
                ]),
              ),
              const SizedBox(height: 16),

              // Headline
              Text(
                'Building Your Vision,\nDelivering Excellence.',
                style: GoogleFonts.playfairDisplay(
                  color: Colors.white, fontSize: 30,
                  fontWeight: FontWeight.w700, height: 1.15),
              ),
              const SizedBox(height: 12),
              Text(
                'Rwanda\'s trusted partner in premium\nconstruction and real estate since 2010.',
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.55), fontSize: 14, height: 1.6),
              ),
              const SizedBox(height: 24),

              // CTA buttons
              Row(children: [
                _GoldButton(label: 'Explore Properties', onTap: () {}),
                const SizedBox(width: 12),
                _OutlineButton(label: 'Contact Us', onTap: () => _launchWhatsApp()),
              ]),
              const SizedBox(height: 28),

              // Featured property carousel card
              featured.when(
                loading: () => _buildCarouselSkeleton(),
                error: (_, __) => const SizedBox.shrink(),
                data: (list) {
                  if (list.isEmpty) return const SizedBox.shrink();
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _startSlideTimer(list.length);
                  });
                  final slide = _currentSlide.clamp(0, list.length - 1);
                  final prop = list[slide];
                  return _buildCarouselCard(prop, list.length, slide);
                },
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildCarouselSkeleton() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: kGold, strokeWidth: 2)),
    );
  }

  Widget _buildCarouselCard(Property prop, int total, int current) {
    return GestureDetector(
      onHorizontalDragEnd: (d) {
        if (d.primaryVelocity! < 0 && current < total - 1) {
          setState(() => _currentSlide = current + 1);
        } else if (d.primaryVelocity! > 0 && current > 0) {
          setState(() => _currentSlide = current - 1);
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(children: [
          // Image
          SizedBox(
            height: 220,
            width: double.infinity,
            child: prop.images.isNotEmpty
                ? CachedNetworkImage(imageUrl: prop.images.first, fit: BoxFit.cover)
                : Container(color: kNavyLight),
          ),
          // Gradient overlay
          Container(height: 220,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Colors.transparent, kNavyDark.withOpacity(0.85)]))),

          // Info card
          Positioned(left: 16, right: 16, bottom: 16,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.15)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('FEATURED LISTING',
                  style: GoogleFonts.inter(color: kGold, fontSize: 9,
                    fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                const SizedBox(height: 4),
                Text(prop.title,
                  style: GoogleFonts.playfairDisplay(color: Colors.white,
                    fontWeight: FontWeight.w700, fontSize: 15),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
                if (prop.location != null)
                  Text(prop.location!,
                    style: GoogleFonts.inter(color: Colors.white.withOpacity(0.55),
                      fontSize: 11)),
              ]),
            )),

          // Dot indicators
          if (total > 1)
            Positioned(top: 12, right: 12,
              child: Column(children: List.generate(total, (i) => Container(
                margin: const EdgeInsets.only(bottom: 4),
                width: 4, height: i == current ? 18 : 4,
                decoration: BoxDecoration(
                  color: i == current ? kGold : Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4))))),
            ),
        ]),
      ),
    );
  }

  // ── SECTION 2: Stats Bar (gold background) ─────────────────────────────
  Widget _buildStatsBar() {
    const stats = [
      ('16+', 'Years of\nExcellence'),
      ('30+', 'Projects\nCompleted'),
      ('80+', 'Happy\nClients'),
      ('2', 'Industry\nAwards'),
    ];

    return Container(
      color: kGold,
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        children: stats.map((s) => Expanded(
          child: Column(children: [
            Text(s.$1,
              style: GoogleFonts.playfairDisplay(
                color: kNavy, fontSize: 28, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(s.$2,
              style: GoogleFonts.inter(
                color: kNavy.withOpacity(0.7), fontSize: 10,
                fontWeight: FontWeight.w600, letterSpacing: 0.5),
              textAlign: TextAlign.center),
          ]),
        )).toList(),
      ),
    );
  }

  // ── SECTION 3: Services ─────────────────────────────────────────────────
  Widget _buildServicesSection() {
    const services = [
      (Icons.home_outlined, 'Property Sales',
        'Connecting buyers and sellers with premium properties across Kigali.'),
      (Icons.apartment_outlined, 'Construction Management',
        'End-to-end management from groundbreaking to handover.'),
      (Icons.architecture_outlined, 'Architecture & Design',
        'Innovative designs blending functionality with elegance.'),
    ];

    return Container(
      color: kCream,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('WHAT WE DO',
          style: GoogleFonts.inter(color: kGold, fontSize: 10,
            fontWeight: FontWeight.w800, letterSpacing: 2.5)),
        const SizedBox(height: 6),
        Text('Our Services',
          style: GoogleFonts.playfairDisplay(
            color: kNavy, fontSize: 28, fontWeight: FontWeight.w700)),
        Container(margin: const EdgeInsets.only(top: 10, bottom: 24),
          width: 48, height: 3,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [kGold, kGoldLight]),
            borderRadius: BorderRadius.circular(2))),

        ...services.map((s) => Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(
              color: Colors.black.withOpacity(0.04), blurRadius: 12,
              offset: const Offset(0, 4))],
          ),
          child: Row(children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: kGold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12)),
              child: Icon(s.$1, color: kGold, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.$2,
                style: GoogleFonts.playfairDisplay(
                  color: kNavy, fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(s.$3,
                style: GoogleFonts.inter(
                  color: Colors.grey[500], fontSize: 12, height: 1.5)),
            ])),
            const Icon(Icons.arrow_forward_ios, color: kGold, size: 14),
          ]),
        )),
      ]),
    );
  }

  // ── SECTION 4: Featured Properties ─────────────────────────────────────
  Widget _buildFeaturedProperties() {
    final propertiesAsync = ref.watch(propertiesProvider);

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('PORTFOLIO',
          style: GoogleFonts.inter(color: kGold, fontSize: 10,
            fontWeight: FontWeight.w800, letterSpacing: 2.5)),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Featured Properties',
            style: GoogleFonts.playfairDisplay(
              color: kNavy, fontSize: 24, fontWeight: FontWeight.w700)),
          TextButton(
            onPressed: () {},
            child: Text('See All', style: GoogleFonts.inter(
              color: kGold, fontWeight: FontWeight.w700, fontSize: 12)),
          ),
        ]),
        Container(margin: const EdgeInsets.only(top: 8, bottom: 20),
          width: 48, height: 3,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [kGold, kGoldLight]),
            borderRadius: BorderRadius.circular(2))),

        propertiesAsync.when(
          loading: () => Column(children: List.generate(2, (_) => Container(
            height: 350, margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: kCream, borderRadius: BorderRadius.circular(20)),
          ))),
          error: (e, _) => Text('Failed to load properties',
            style: GoogleFonts.inter(color: Colors.grey)),
          data: (list) => list.isEmpty
            ? Center(child: Text('No properties available',
                style: GoogleFonts.inter(color: Colors.grey)))
            : Column(children: list.take(3).map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: PropertyCard(property: p),
              )).toList()),
        ),
      ]),
    );
  }

  // ── SECTION 5: Why BYD ─────────────────────────────────────────────────
  Widget _buildWhyByd() {
    const points = [
      'Premium materials & certified contractors',
      'On-time delivery, always',
      'Transparent pricing with no hidden fees',
      'Dedicated after-sales support',
    ];

    return Container(
      color: kNavy,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('WHY BYD',
          style: GoogleFonts.inter(color: kGold, fontSize: 10,
            fontWeight: FontWeight.w800, letterSpacing: 2.5)),
        const SizedBox(height: 8),
        Text('A partner you can trust for life',
          style: GoogleFonts.playfairDisplay(
            color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700,
            height: 1.25)),
        const SizedBox(height: 12),
        Text(
          'From the first consultation to the final handover, we are committed to exceeding your expectations with craftsmanship, integrity, and a relentless attention to detail.',
          style: GoogleFonts.inter(
            color: Colors.white.withOpacity(0.6), fontSize: 13, height: 1.65)),
        const SizedBox(height: 24),
        ...points.map((p) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 20, height: 20,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: kGold),
              child: const Icon(Icons.check, color: Colors.white, size: 12)),
            const SizedBox(width: 12),
            Expanded(child: Text(p,
              style: GoogleFonts.inter(
                color: Colors.white.withOpacity(0.75), fontSize: 13))),
          ]),
        )),
        const SizedBox(height: 24),
        _GoldButton(label: 'Discover Our Story', onTap: () {}),
      ]),
    );
  }

  // ── SECTION 6: CTA Banner ───────────────────────────────────────────────
  Widget _buildCta() {
    return Container(
      color: kGold,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(children: [
        Text('Ready to start your project?',
          style: GoogleFonts.playfairDisplay(
            color: kNavy, fontSize: 26, fontWeight: FontWeight.w700),
          textAlign: TextAlign.center),
        const SizedBox(height: 10),
        Text('Get in touch today and let our experts turn your vision into reality.',
          style: GoogleFonts.inter(
            color: kNavy.withOpacity(0.7), fontSize: 14, height: 1.5),
          textAlign: TextAlign.center),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          ElevatedButton(
            onPressed: _launchWhatsApp,
            style: ElevatedButton.styleFrom(
              backgroundColor: kNavy, foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50)),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            ),
            child: Text('Contact Us Now',
              style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13)),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: kNavy,
              side: const BorderSide(color: kNavy, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50)),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            ),
            child: Text('Browse',
              style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13)),
          ),
        ]),
      ]),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────
  Future<void> _launchWhatsApp() async {
    final uri = Uri.parse(
        'https://wa.me/250788661932?text=Hello%20BYD%20Properties!%20I%20am%20interested%20in%20your%20real%20estate%20services.');
    if (await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _showProfileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 12),
          Container(width: 40, height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[200], borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.person_outline, color: kNavy),
            title: Text('Profile', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: kNavy)),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined, color: kNavy),
            title: Text('Settings', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: kNavy)),
            onTap: () => Navigator.pop(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: Text('Sign Out', style: GoogleFonts.inter(
              fontWeight: FontWeight.w600, color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              ref.read(authProvider.notifier).signOut();
            },
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}

// ── Shared Button Widgets ────────────────────────────────────────────────────
class _GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _GoldButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: kGold,
          borderRadius: BorderRadius.circular(50),
          boxShadow: [BoxShadow(
            color: kGold.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))],
        ),
        child: Text(label,
          style: GoogleFonts.inter(color: Colors.white,
            fontWeight: FontWeight.w700, fontSize: 13)),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _OutlineButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Text(label,
          style: GoogleFonts.inter(color: Colors.white,
            fontWeight: FontWeight.w700, fontSize: 13)),
      ),
    );
  }
}

// ── Dot Grid Painter ─────────────────────────────────────────────────────────
class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const spacing = 40.0;
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..style = PaintingStyle.fill;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.5, paint);
      }
    }
  }
  @override
  bool shouldRepaint(_DotGridPainter _) => false;
}


