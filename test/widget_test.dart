import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sri_tabemashou_web_page/data/menu_data.dart';
import 'package:sri_tabemashou_web_page/data/site_data.dart';
import 'package:sri_tabemashou_web_page/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('menu, gallery, and package datasets are populated', () {
    expect(menuItems.length, 8);
    expect(showcaseDishes.length, 9);
    expect(galleryItems.length, 11);
    expect(diningPackages.length, 3);
  });

  testWidgets('TabemashouApp navigates cleanly across all 6 mockup pages',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Future<void> settleFrames() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.pumpWidget(const TabemashouApp());
    await settleFrames();

    // 1. Home page + Hero Drop-Build Food Animation
    expect(find.text('Where Three'), findsOneWidget);
    expect(find.text('Cuisines'), findsOneWidget);
    expect(find.text('The Stone Bowl'), findsOneWidget);
    expect(find.text('Bestseller'), findsOneWidget);

    await tester.tap(find.text('DUMPLINGS'));
    await settleFrames();
    expect(find.text('The Steamer'), findsOneWidget);

    await tester.tap(find.text('CHICKEN'));
    await settleFrames();
    expect(find.text('The Crunch Bucket'), findsOneWidget);

    // 2. About page
    await tester.tap(find.text('About').first);
    await settleFrames();
    expect(find.text('Our Story'), findsOneWidget);
    expect(find.text('One Table'), findsOneWidget);
    expect(find.text('Chef Sri'), findsOneWidget);

    // 3. Menus page
    await tester.tap(find.text('Menus').first);
    await settleFrames();
    expect(find.text('Salmon Nigiri Set (8 pcs)'), findsOneWidget);
    expect(find.text('Sri Tonkotsu Ramen'), findsOneWidget);
    expect(find.text('Wok Hakka Noodles'), findsOneWidget);

    // 4. Gallery page
    await tester.tap(find.text('Gallery').first);
    await settleFrames();
    expect(find.text('Moments and'), findsOneWidget);
    expect(find.text('Flavours'), findsOneWidget);

    // 5. Private Dining page
    await tester.tap(find.text('Private Dining').first);
    await settleFrames();
    expect(find.text('for Unforgettable Moments'), findsOneWidget);
    expect(find.text('MOST LOVED'), findsOneWidget);

    // 6. Contact / Reserve a Table page
    await tester.tap(find.text('Contact').first);
    await settleFrames();
    expect(find.text('Reserve Your '), findsOneWidget);
    expect(find.text('Open in Google Maps'), findsOneWidget);
  });
}
