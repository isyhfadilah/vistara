import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../destinations/presentation/providers/destinations_provider.dart';
import '../widgets/iconic_hero_section.dart';
import '../widgets/landing_sections.dart';

class LandingPage extends ConsumerStatefulWidget {
  const LandingPage({super.key});

  @override
  ConsumerState<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends ConsumerState<LandingPage> {
  final _heroSearchController = TextEditingController();
  final _storyKey = GlobalKey();
  final _galleryKey = GlobalKey();

  @override
  void dispose() {
    _heroSearchController.dispose();
    super.dispose();
  }

  void _scrollToSection(GlobalKey key) {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
      alignment: 0.04,
    );
  }

  void _submitSearch([String? customQuery]) {
    final query = (customQuery ?? _heroSearchController.text).trim();
    if (query.isEmpty) {
      // Tanpa kata kunci: arahkan user menelusuri konten Landing Page ke bawah
      _scrollToSection(
        _storyKey.currentContext != null ? _storyKey : _galleryKey,
      );
      return;
    }
    ref.read(destinationCategoryProvider.notifier).select('Semua');
    ref.read(destinationSearchProvider.notifier).update(query);
    context.goNamed('destinations');
  }

  @override
  Widget build(BuildContext context) {
    final destinations = ref.watch(destinationsProvider);
    final savedIds = ref.watch(savedDestinationsProvider);
    final size = MediaQuery.sizeOf(context);
    final isDesktop = size.width >= 820;
    final isCompactMobile = size.width < 420;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Chapter 1: 100% Full-Bleed Cinematic Viewport Hero + Floating Transparent Navbar
            IconicHeroSection(
              featuredDestinations: destinations,
              searchController: _heroSearchController,
              isDesktop: isDesktop,
              isCompactMobile: isCompactMobile,
              viewportHeight: size.height,
              onSubmitSearch: _submitSearch,
              onOpenDestination: (dest) => context.pushNamed(
                'destination-detail',
                pathParameters: {'id': dest.id},
              ),
              onExplore: () => _scrollToSection(_galleryKey),
              onReservations: () => context.goNamed('reservations'),
              onLogin: () => context.goNamed('login'),
            ),

            // Chapter 2 & 3: Warm Paper Editorial Canvas (#FAF7F2)
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageX(isDesktop),
                  ),
                  child: Column(
                    children: [
                      // Editorial Asymmetric Story Spread
                      if (destinations.isNotEmpty) ...[
                        SizedBox(height: AppSpacing.sectionY(isDesktop)),
                        EditorialStorySpread(
                          key: _storyKey,
                          destination: destinations.length > 1
                              ? destinations[1]
                              : destinations.first,
                          isDesktop: isDesktop,
                          onOpenDestination: () {
                            final spot = destinations.length > 1
                                ? destinations[1]
                                : destinations.first;
                            context.pushNamed(
                              'destination-detail',
                              pathParameters: {'id': spot.id},
                            );
                          },
                          onReserve: () {
                            final spot = destinations.length > 1
                                ? destinations[1]
                                : destinations.first;
                            context.pushNamed(
                              'reservation-create',
                              pathParameters: {'id': spot.id},
                            );
                          },
                        ),
                      ],

                      SizedBox(height: AppSpacing.sectionY(isDesktop)),

                      // Interactive Magazine Gallery with Terracotta Underline Tabs
                      EditorialGallerySection(
                        key: _galleryKey,
                        destinations: destinations,
                        savedIds: savedIds,
                        isDesktop: isDesktop,
                        onOpenDestination: (dest) => context.pushNamed(
                          'destination-detail',
                          pathParameters: {'id': dest.id},
                        ),
                        onToggleSave: (id) => ref
                            .read(savedDestinationsProvider.notifier)
                            .toggle(id),
                        onViewAll: () => context.goNamed('destinations'),
                      ),

                      SizedBox(height: AppSpacing.sectionY(isDesktop)),
                    ],
                  ),
                ),
              ),
            ),

            // Chapter 4: Full-Bleed Signature Terracotta Coral Band (#D95D39)
            SignatureTerracottaBand(
              destinations: destinations,
              isDesktop: isDesktop,
              onReserve: (dest) => context.pushNamed(
                'reservation-create',
                pathParameters: {'id': dest.id},
              ),
              onOpenDetail: (dest) => context.pushNamed(
                'destination-detail',
                pathParameters: {'id': dest.id},
              ),
            ),

            // Chapter 5: Full-Bleed Warm Espresso Editorial Footer (#161311)
            EditorialDarkFooter(
              isDesktop: isDesktop,
              onExplore: () => _scrollToSection(_galleryKey),
              onReservations: () => context.goNamed('reservations'),
              onLogin: () => context.goNamed('login'),
            ),
          ],
        ),
      ),
    );
  }
}
