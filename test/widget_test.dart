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
          'id': 'pizza',
          'tab_label': 'PIZZA',
          'title': 'The Fire Pizza',
          'subtitle': 'Charred crust. Sweet corn. Herb cheese.',
          'size_label': '10 inch · 6 slices',
          'options': ['Cheese & Herb', 'Sweet Corn', 'Spicy Paneer'],
          'start_still_url': '',
          'build_video_url': '',
          'end_plate_url': 'assets/menu/noodles.png',
          'end_plate_alt': 'Wood-fired cheese and sweet corn pizza',
          'reveal_seconds': 2.0,
          'object_position': '50% 50%',
          'sort_order': 4,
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

    test('HeroAnimationModel trusts image-only dishes and rejects untrusted URLs', () {
      final imageOnly = HeroAnimationModel.fromJson({
        'id': 'pizza',
        'tab_label': 'PIZZA',
        'title': 'The Fire Pizza',
        'subtitle': 'Charred crust.',
        'start_still_url': '',
        'build_video_url': '',
        'end_plate_url': 'https://images.unsplash.com/photo-1513104890138-7c749659a591',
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

    // 1. Home page loaded live from Supabase + verify continuous auto-advance loop
    expectSharedHeaderAndFooter();
    expect(find.text('The Stone Bowl'), findsOneWidget);
    expect(find.text('Veg Noodles'), findsOneWidget);
    expect(find.text('Salmon Sushi'), findsOneWidget);

    // Wait past autoAdvanceDelay (1800ms) -> auto-advances to Dish 2 (The Steamer)
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump();
    expect(find.text('The Steamer'), findsOneWidget);

    // Wait again -> auto-advances to Dish 3 (The Crunch Bucket)
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump();
    expect(find.text('The Crunch Bucket'), findsOneWidget);

    // Wait again -> auto-advances to Dish 4 (image-only animated The Fire Pizza)
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump();
    expect(find.text('The Fire Pizza'), findsOneWidget);
    expect(find.text('Cheese & Herb'), findsOneWidget);

    // Wait past image build duration (2800ms) + autoAdvanceDelay (1800ms) -> loops back to Dish 1
    await tester.pump(const Duration(milliseconds: 2900));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump();
    expect(find.text('The Stone Bowl'), findsOneWidget);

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

    // 6. Contact / Reservation submission to Supabase
    await tester.tap(find.text('Contact').first);
    await settleFrames();
    expectSharedHeaderAndFooter();
    expect(find.text('Reserve Your '), findsOneWidget);
    await controller.submitTableReservation(
      fullName: 'Vamsi',
      phone: '+91 9848012345',
      email: 'vamsi@example.com',
      date: DateTime.now().add(const Duration(days: 1)),
      time: '7:30 PM',
      guests: '4 Guests',
      occasion: 'Birthday',
      specialRequests: 'Window table',
    );
    expect(postedTables, contains('table_reservations'));
  });
}
