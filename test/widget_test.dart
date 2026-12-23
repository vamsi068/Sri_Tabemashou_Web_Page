import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sri_tabemashou_web_page/core/security_guard.dart';
import 'package:sri_tabemashou_web_page/main.dart';
import 'package:sri_tabemashou_web_page/models/backend_models.dart';
import 'package:sri_tabemashou_web_page/services/supabase_service.dart';
import 'package:sri_tabemashou_web_page/state/storefront_controller.dart';

http.Response _jsonResponse(Object data, [int status = 200]) => http.Response(
      jsonEncode(data),
      status,
      headers: const {'content-type': 'application/json; charset=utf-8'},
    );

http.Client _createMockSupabaseClient({
  void Function(http.Request req)? onPost,
}) {
  return MockClient((req) async {
    // Verify publishable key header is always sent and HTTPS is enforced
    expect(req.url.scheme, 'https');
    expect(req.headers['apikey'], isNotNull);

    if (req.method == 'POST') {
      expect(req.headers['Prefer'], 'return=minimal');
      onPost?.call(req);
      return http.Response('', 201);
    }

    final path = req.url.path;
    if (path.endsWith('/site_settings')) {
      return _jsonResponse([
        {
          'id': 'default',
          'brand_name': 'SRI TABEMASHOU',
          'tagline': 'JAPANESE • THAI • INDO-CHINESE',
          'city': 'Vijayawada',
          'established_year': '2018',
          'address': 'Shop 14, Main Road, Vijayawada',
          'open_hours': 'Open Daily 11 AM – 11 PM',
          'phone_primary': '+91 88859 99948',
          'email_reservations': 'sritabemashou@gmail.com',
          'hero_eyebrow': 'JAPANESE • THAI • INDO-CHINESE',
          'hero_subtitle': 'Live backend powered restaurant.',
          'about_story': 'Crafted live in Vijayawada.',
          'chef_name': 'Chef Sri',
          'chef_title': 'EXECUTIVE CHEF & FOUNDER',
          'guest_rating': 4.9,
        }
      ]);
    }
    if (path.endsWith('/public_restaurant_profile')) {
      return _jsonResponse([
        {
          'id': '80000001',
          'name': 'sri tabemashou',
          'cuisines': ['Japanese', 'Thai', 'Indo-Chinese'],
          'rating': 4.9,
          'location': 'Shop 14, Main Road, Vijayawada',
          'is_open': true,
        }
      ]);
    }
    if (path.endsWith('/menu_items')) {
      return _jsonResponse([
        {
          'id': 'ITEM-1',
          'name': 'Veg Noodles',
          'category': 'Indo-Chinese',
          'price': 199.0,
          'rating': 4.8,
          'review_count': '150+',
          'description': 'Fresh wok-tossed noodles from Supabase.',
          'image_url': 'assets/menu/noodles.png',
          'is_veg': true,
          'is_available': true,
          'is_bestseller': true,
          'badge': 'SIGNATURE',
          'serves': 'Serves 1-2',
          'spice_level': 2,
          'sort_order': 1,
        },
        {
          'id': 'ITEM-2',
          'name': 'Salmon Sushi',
          'category': 'Japanese',
          'price': 649.0,
          'rating': 4.9,
          'review_count': '320+',
          'description': 'Fresh salmon nigiri from Supabase.',
          'image_url': 'assets/menu/sushi.png',
          'is_veg': false,
          'is_available': true,
          'is_bestseller': false,
          'badge': 'CHEF PICK',
          'serves': 'Serves 1-2',
          'spice_level': 0,
          'sort_order': 2,
        },
      ]);
    }
    if (path.endsWith('/hero_animations')) {
      return _jsonResponse([
        {
          'id': 'bibimbap',
          'tab_label': 'BIBIMBAP',
          'title': 'The Stone Bowl',
          'subtitle': 'Sizzling rice. Bulgogi beef. Gochujang.',
          'start_still_url': 'https://images.higgs.ai/start.webp',
          'build_video_url': 'https://d8j0ntlcm91z4.cloudfront.net/build.mp4',
          'end_plate_url': 'https://images.higgs.ai/end.webp',
          'end_plate_alt': 'Stone pot bibimbap',
          'reveal_seconds': 2.0,
          'object_position': '62% 50%',
          'sort_order': 1,
        },
        {
          'id': 'dumplings',
          'tab_label': 'DUMPLINGS',
          'title': 'The Steamer',
          'subtitle': 'Pork and chive. Chili soy. Twelve pieces.',
          'start_still_url': 'https://images.higgs.ai/start2.webp',
          'build_video_url': 'https://d8j0ntlcm91z4.cloudfront.net/build2.mp4',
          'end_plate_url': 'https://images.higgs.ai/end2.webp',
          'end_plate_alt': 'Steamed dumplings',
          'reveal_seconds': 2.2,
          'object_position': '60% 50%',
          'sort_order': 2,
        },
        {
          'id': 'chicken',
          'tab_label': 'CHICKEN',
          'title': 'The Crunch Bucket',
          'subtitle': 'Double fried. Sticky glaze. Sesame.',
          'size_label': '8 pieces',
          'options': ['Soy garlic', 'Yangnyeom', 'Honey butter'],
          'start_still_url': 'https://images.higgs.ai/start3.webp',
          'build_video_url': 'https://d8j0ntlcm91z4.cloudfront.net/build3.mp4',
          'end_plate_url': 'https://images.higgs.ai/end3.webp',
          'end_plate_alt': 'Korean fried chicken',
          'reveal_seconds': 1.9,
          'object_position': '62% 50%',
          'sort_order': 3,
        },
        {
          'id': 'burger',
          'tab_label': 'BURGER',
          'title': 'The Smash Burger',
          'subtitle': 'Double seared patty. Melted cheddar. House sauce.',
          'size_label': 'Brioche bun · Served hot',
          'options': ['Classic Smash', 'Crispy Chicken', 'Peri-Peri Veg'],
          'start_still_url': '',
          'build_video_url': 'videos/burger_build.mp4',
          'end_plate_url': '',
          'end_plate_alt': 'Double smash burger with melted cheddar',
          'reveal_seconds': 6.2,
          'object_position': '50% 50%',
          'sort_order': 4,
        },
        {
          'id': 'pizza',
          'tab_label': 'PIZZA',
          'title': 'The Fire Pizza',
          'subtitle': 'Charred crust. Sweet corn. Herb cheese.',
          'size_label': '10 inch · 6 slices',
          'options': ['Cheese & Herb', 'Sweet Corn', 'Spicy Paneer'],
          'start_still_url': '',
          'build_video_url': 'videos/pizza_build.mp4',
          'end_plate_url': '',
          'end_plate_alt': 'Wood-fired cheese and sweet corn pizza',
          'reveal_seconds': 4.2,
          'object_position': '50% 50%',
          'sort_order': 5,
        },
        {
          'id': 'sandwich',
          'tab_label': 'SANDWICH',
          'title': 'The Pressed Melt',
          'subtitle': 'Toasted brioche. Melted cheddar. House slaw.',
          'size_label': 'Served warm',
          'options': ['Classic Veg', 'Crispy Chicken', 'Club'],
          'start_still_url': '',
          'build_video_url': '',
          'end_plate_url': 'assets/menu/noodles.png',
          'end_plate_alt': 'Grilled pressed sandwich',
          'reveal_seconds': 2.0,
          'object_position': '50% 50%',
          'sort_order': 6,
        },
        {
          'id': 'fried_chicken',
          'tab_label': 'FRIED CHICKEN',
          'title': 'The Crispy Fried Chicken',
          'subtitle': 'Golden crispy drumsticks. Fiery spice dust. House dip.',
          'size_label': '6 pieces · Served hot',
          'options': ['Classic Crispy', 'Peri-Peri', 'Smoky Garlic'],
          'start_still_url': '',
          'build_video_url': 'videos/fried_chicken_build.mp4',
          'end_plate_url': '',
          'end_plate_alt': 'Crispy golden fried chicken bucket',
          'reveal_seconds': 6.2,
          'object_position': '50% 50%',
          'sort_order': 7,
        },
        {
          'id': 'milkshakes',
          'tab_label': 'MILKSHAKES',
          'title': 'The Classic Shake',
          'subtitle': 'Chilled whole milk. Smooth scoop. Whipped cream.',
          'size_label': '350 ml',
          'options': ['Vanilla', 'Strawberry', 'Chocolate'],
          'start_still_url': '',
          'build_video_url': '',
          'end_plate_url': '',
          'end_plate_alt': 'Classic chocolate brownie milkshake',
          'reveal_seconds': 2.0,
          'object_position': '50% 45%',
          'sort_order': 8,
        },
      ]);
    }
    if (path.endsWith('/gallery_items')) {
      return _jsonResponse([
        {
          'id': 'g1',
          'title': 'Signature Ramen',
          'category': 'Food',
          'image_url': 'assets/pages/gallery_1_ramen.png',
          'caption': 'Live from Supabase.',
          'sort_order': 1,
        },
      ]);
    }
    if (path.endsWith('/dining_packages')) {
      return _jsonResponse([
        {
          'id': 'celebration',
          'name': 'The Celebration (16–30 Guests)',
          'guests_label': 'For 16 – 30 Guests',
          'description': 'Milestone celebration package.',
          'features': ['4-Course Menu', 'Decor & Floral'],
          'price_per_guest': 1990,
          'image_url': 'assets/pages/pkg_2_celebration.png',
          'is_most_loved': true,
          'sort_order': 1,
        },
      ]);
    }
    return _jsonResponse([]);
  });
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('SecurityGuard Firewall Tests', () {
    test('sanitizes XSS tags and dangerous schemes', () {
      expect(
        SecurityGuard.sanitize('<script>alert(1)</script>Vamsi'),
        'alert(1)Vamsi',
      );
      expect(
        SecurityGuard.sanitize('javascript:alert(1) Hello'),
        'alert(1) Hello',
      );
    });

    test('validates media URL allow-list strictly', () {
      expect(SecurityGuard.isTrustedMediaUrl('assets/menu/sushi.png'), isTrue);
      expect(
        SecurityGuard.isTrustedMediaUrl('https://zevojyhbujsyieftyamz.supabase.co/storage/v1/a.png'),
        isTrue,
      );
      expect(SecurityGuard.isTrustedMediaUrl('http://evil.example/x.png'), isFalse);
      expect(SecurityGuard.isTrustedMediaUrl('https://evil.example/x.png'), isFalse);
      expect(SecurityGuard.isTrustedMediaUrl('javascript:alert(1)'), isFalse);
      expect(SecurityGuard.isTrustedMediaUrl('assets/../secret.txt'), isFalse);
    });

    test('rate limiter throttles rapid duplicate actions', () {
      final limiter = ActionRateLimiter(cooldown: const Duration(seconds: 10));
      expect(limiter.checkAndRecord('reservation'), isNull);
      expect(limiter.checkAndRecord('reservation'), isNotNull);
    });

    test('HeroAnimationModel trusts bundled video and image-only dishes, rejects untrusted URLs', () {
      final bundledVideo = HeroAnimationModel.fromJson({
        'id': 'pizza',
        'tab_label': 'PIZZA',
        'title': 'The Fire Pizza',
        'subtitle': 'Charred crust.',
        'start_still_url': '',
        'build_video_url': '',
        'end_plate_url': '',
      });
      expect(bundledVideo.hasVideo, isTrue);
      expect(bundledVideo.buildVideoUrl, 'videos/pizza_build.mp4');
      expect(bundledVideo.hasTrustedMedia, isTrue);

      final shawarma = HeroAnimationModel.fromJson({
        'id': 'shawarma',
        'tab_label': 'SHAWARMA',
        'title': 'The Grill Shawarma',
        'subtitle': 'Char-grilled chicken.',
        'start_still_url': '',
        'build_video_url': '',
        'end_plate_url': '',
      });
      expect(shawarma.hasVideo, isTrue);
      expect(shawarma.buildVideoUrl, 'videos/shawarma_build.mp4');
      expect(shawarma.hasTrustedMedia, isTrue);

      final noodles = HeroAnimationModel.fromJson({
        'id': 'noodles',
        'tab_label': 'NOODLES',
        'title': 'The Wok Noodles',
        'subtitle': 'Smoky wok toss.',
        'start_still_url': '',
        'build_video_url': '',
        'end_plate_url': '',
      });
      expect(noodles.buildVideoUrl, 'videos/noodles_build.mp4');
      expect(noodles.hasTrustedMedia, isTrue);

      final friedRice = HeroAnimationModel.fromJson({
        'id': 'fried_rice',
        'tab_label': 'FRIED RICE',
        'title': 'The Sizzling Fried Rice',
        'subtitle': 'Wok-seared grains.',
        'start_still_url': '',
        'build_video_url': '',
        'end_plate_url': '',
      });
      expect(friedRice.buildVideoUrl, 'videos/fried_rice_build.mp4');
      expect(friedRice.hasTrustedMedia, isTrue);

      final friedChicken = HeroAnimationModel.fromJson({
        'id': 'fried_chicken',
        'tab_label': 'FRIED CHICKEN',
        'title': 'The Crispy Fried Chicken',
        'subtitle': 'Golden crispy drumsticks.',
        'start_still_url': '',
        'build_video_url': 'videos/fried_chicken_build.mp4',
        'end_plate_url': '',
      });
      expect(friedChicken.hasVideo, isTrue);
      expect(friedChicken.hasTrustedMedia, isTrue);

      final imageOnly = HeroAnimationModel.fromJson({
        'id': 'sandwich',
        'tab_label': 'SANDWICH',
        'title': 'The Pressed Melt',
        'subtitle': 'Toasted brioche.',
        'start_still_url': '',
        'build_video_url': '',
        'end_plate_url': 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af',
      });
      expect(imageOnly.hasVideo, isFalse);
      expect(imageOnly.hasTrustedMedia, isTrue);

      final untrusted = HeroAnimationModel.fromJson({
        'id': 'evil',
        'tab_label': 'EVIL',
        'title': 'Bad Dish',
        'subtitle': 'Untrusted',
        'start_still_url': '',
        'build_video_url': 'https://evil.example/a.mp4',
        'end_plate_url': 'https://images.unsplash.com/photo-1513104890138-7c749659a591',
      });
      expect(untrusted.hasTrustedMedia, isFalse);
    });
  });

  testWidgets('TabemashouApp renders all 6 pages dynamically from Supabase backend',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final postedTables = <String>[];
    final controller = StorefrontController(
      service: SupabaseService(
        client: _createMockSupabaseClient(
          onPost: (req) => postedTables.add(req.url.pathSegments.last),
        ),
      ),
    );
    addTearDown(controller.dispose);

    Future<void> settleFrames() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.pumpWidget(TabemashouApp(controller: controller));
    await settleFrames();

    void expectSharedHeaderAndFooter() {
      expect(find.text('SRI TABEMASHOU'), findsAtLeastNWidgets(2));
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('Visit'), findsOneWidget);
    }

    // 1. Home page loaded live from Supabase + verify exact requested Hero order
    // (Burger -> Sandwich -> Pizza -> Chicken -> Dumplings -> Fried Chicken -> Milkshakes -> Bibimbap)
    expectSharedHeaderAndFooter();
    expect(find.textContaining('VEG FRIED SNACKS'), findsOneWidget);
    expect(find.text('The Smash Burger'), findsOneWidget);
    expect(find.text('Veg Noodles'), findsOneWidget);
    expect(find.text('Salmon Sushi'), findsOneWidget);

    // Wait past autoAdvanceDelay (1800ms) -> auto-advances to Dish 2 (The Pressed Melt - image animated)
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump();
    expect(find.text('The Pressed Melt'), findsOneWidget);

    // Wait past image build duration (2800ms) + autoAdvanceDelay (1800ms) -> Dish 3 (The Fire Pizza)
    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump();
    expect(find.text('The Fire Pizza'), findsOneWidget);
    expect(find.text('Cheese & Herb'), findsOneWidget);

    // Wait -> Dish 4 (The Crunch Bucket)
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump();
    expect(find.text('The Crunch Bucket'), findsOneWidget);

    // Wait -> Dish 5 (The Steamer)
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump();
    expect(find.text('The Steamer'), findsOneWidget);

    // Wait -> Dish 6 (The Crispy Fried Chicken)
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump();
    expect(find.text('The Crispy Fried Chicken'), findsOneWidget);

    // Wait -> Dish 7 (The Classic Shake)
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump();
    expect(find.text('The Classic Shake'), findsOneWidget);

    // Wait -> Dish 8 (The Stone Bowl / Bibimbap)
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump();
    expect(find.text('The Stone Bowl'), findsOneWidget);

    // Wait -> loops continuously back to Dish 1 (The Smash Burger)
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump();
    expect(find.text('The Smash Burger'), findsOneWidget);

    // 2. About page
    await tester.tap(find.text('About').first);
    await settleFrames();
    expectSharedHeaderAndFooter();
    expect(find.text('Our Story'), findsOneWidget);
    expect(find.text('Chef Sri'), findsOneWidget);

    // 3. Menus page
    await tester.tap(find.text('Menus').first);
    await settleFrames();
    expectSharedHeaderAndFooter();
    expect(find.text('Veg Noodles'), findsOneWidget);

    // 4. Gallery page
    await tester.tap(find.text('Gallery').first);
    await settleFrames();
    expectSharedHeaderAndFooter();
    expect(find.text('Moments and'), findsOneWidget);

    // 5. Private Dining page
    await tester.tap(find.text('Private Dining').first);
    await settleFrames();
    expectSharedHeaderAndFooter();
    expect(find.text('MOST LOVED'), findsOneWidget);

    // 6. Contact / Share Your Suggestions submission to Supabase
    await tester.tap(find.text('Contact').first);
    await settleFrames();
    expectSharedHeaderAndFooter();
    expect(find.text('Share Your '), findsOneWidget);
    expect(find.text('Suggestions'), findsOneWidget);
    expect(find.text('Submit Suggestion'), findsOneWidget);
    await controller.submitGuestSuggestion(
      fullName: 'Vamsi',
      phone: '+91 9848012345',
      email: 'vamsi@example.com',
      category: 'Food',
      rating: 5,
      suggestion: 'Loved the wood-fired pizza and smash burger!',
    );
    expect(postedTables, contains('guest_suggestions'));
  });
}
