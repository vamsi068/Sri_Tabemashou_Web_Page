import '../core/security_guard.dart';

class RestaurantProfile {
  const RestaurantProfile({
    required this.brandName,
    required this.tagline,
    required this.city,
    required this.establishedYear,
    required this.address,
    required this.openHours,
    required this.lastOrderNote,
    required this.phonePrimary,
    required this.phoneSecondary,
    required this.emailReservations,
    required this.emailGeneral,
    required this.heroEyebrow,
    required this.heroSubtitle,
    required this.aboutStory,
    required this.chefName,
    required this.chefTitle,
    required this.guestRating,
    required this.cuisines,
    required this.isOpen,
  });

  final String brandName;
  final String tagline;
  final String city;
  final String establishedYear;
  final String address;
  final String openHours;
  final String lastOrderNote;
  final String phonePrimary;
  final String phoneSecondary;
  final String emailReservations;
  final String emailGeneral;
  final String heroEyebrow;
  final String heroSubtitle;
  final String aboutStory;
  final String chefName;
  final String chefTitle;
  final double guestRating;
  final List<String> cuisines;
  final bool isOpen;

  static const String defaultHeroEyebrow =
      'BURGER  •  SANDWICH  •  PIZZA  •  SHAWARMA  •  VEG FRIED SNACKS  •  INDO-CHINESE  •  FRIED CHICKEN  •  WAFFLES  •  MOCKTAILS  •  FALOODA  •  PLAIN SCOOPS  •  MILKSHAKES  •  THICKSHAKES';

  factory RestaurantProfile.fromBackend({
    Map<String, dynamic>? settings,
    Map<String, dynamic>? restaurant,
  }) {
    final rawCuisines = restaurant?['cuisines'];
    final cuisinesList = rawCuisines is List
        ? rawCuisines.map((e) => SecurityGuard.sanitize(e.toString(), maxLength: 40)).where((e) => e.isNotEmpty).toList()
        : <String>[];

    final rawName = (settings?['brand_name'] ?? restaurant?['name'] ?? '').toString().trim();
    final brandName = rawName.isEmpty ? 'SRI TABEMASHOU' : rawName.toUpperCase();
    final location = (settings?['address'] ?? restaurant?['location'] ?? '').toString().trim();
    final ratingVal = (settings?['guest_rating'] as num?)?.toDouble() ??
        ((restaurant?['rating'] as num?)?.toDouble() ?? 0.0);

    final rawEyebrow = SecurityGuard.sanitize(
      (settings?['hero_eyebrow'] ?? '').toString(),
      maxLength: 260,
    );
    final normalizedEyebrow = rawEyebrow.replaceAll(RegExp(r'\s+'), ' ').toUpperCase();
    final heroEyebrow = rawEyebrow.isEmpty ||
            normalizedEyebrow == 'JAPANESE • THAI • INDO-CHINESE'
        ? defaultHeroEyebrow
        : rawEyebrow;

    return RestaurantProfile(
      brandName: SecurityGuard.sanitize(brandName, maxLength: 60),
      tagline: SecurityGuard.sanitize(
        (settings?['tagline'] ?? (cuisinesList.isNotEmpty ? cuisinesList.join(' • ').toUpperCase() : '')).toString(),
        maxLength: 80,
      ),
      city: SecurityGuard.sanitize((settings?['city'] ?? 'Vijayawada').toString(), maxLength: 40),
      establishedYear: SecurityGuard.sanitize((settings?['established_year'] ?? '2018').toString(), maxLength: 10),
      address: SecurityGuard.sanitize(location, maxLength: 180),
      openHours: SecurityGuard.sanitize((settings?['open_hours'] ?? '').toString(), maxLength: 60),
      lastOrderNote: SecurityGuard.sanitize((settings?['last_order_note'] ?? '').toString(), maxLength: 80),
      phonePrimary: SecurityGuard.sanitize((settings?['phone_primary'] ?? '').toString(), maxLength: 30),
      phoneSecondary: SecurityGuard.sanitize((settings?['phone_secondary'] ?? '').toString(), maxLength: 30),
      emailReservations: SecurityGuard.sanitize((settings?['email_reservations'] ?? '').toString(), maxLength: 80),
      emailGeneral: SecurityGuard.sanitize((settings?['email_general'] ?? '').toString(), maxLength: 80),
      heroEyebrow: heroEyebrow,
      heroSubtitle: SecurityGuard.sanitize((settings?['hero_subtitle'] ?? '').toString(), maxLength: 280),
      aboutStory: SecurityGuard.sanitize((settings?['about_story'] ?? '').toString(), maxLength: 600),
      chefName: SecurityGuard.sanitize((settings?['chef_name'] ?? '').toString(), maxLength: 50),
      chefTitle: SecurityGuard.sanitize((settings?['chef_title'] ?? '').toString(), maxLength: 60),
      guestRating: ratingVal > 0 ? ratingVal : 4.9,
      cuisines: cuisinesList,
      isOpen: (restaurant?['is_open'] as bool?) ?? true,
    );
  }
}

class MenuItemModel {
  const MenuItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.description,
    required this.imageUrl,
    required this.isVeg,
    required this.isAvailable,
    required this.isBestseller,
    required this.badge,
    required this.serves,
    required this.spiceLevel,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final String category;
  final double price;
  final double rating;
  final String reviewCount;
  final String description;
  final String imageUrl;
  final bool isVeg;
  final bool isAvailable;
  final bool isBestseller;
  final String badge;
  final String serves;
  final int spiceLevel;
  final int sortOrder;

  String get formattedPrice =>
      price == price.roundToDouble() ? '₹${price.toInt()}' : '₹${price.toStringAsFixed(2)}';

  String get safeImageUrl =>
      SecurityGuard.isTrustedMediaUrl(imageUrl) ? imageUrl.trim() : '';

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: (json['id'] ?? '').toString(),
      name: SecurityGuard.sanitize((json['name'] ?? '').toString(), maxLength: 80),
      category: SecurityGuard.sanitize((json['category'] ?? 'General').toString(), maxLength: 40),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      reviewCount: SecurityGuard.sanitize((json['review_count'] ?? '100+').toString(), maxLength: 20),
      description: SecurityGuard.sanitize((json['description'] ?? '').toString(), maxLength: 240),
      imageUrl: (json['image_url'] ?? '').toString().trim(),
      isVeg: (json['is_veg'] as bool?) ?? false,
      isAvailable: (json['is_available'] as bool?) ?? true,
      isBestseller: (json['is_bestseller'] as bool?) ?? false,
      badge: SecurityGuard.sanitize((json['badge'] ?? '').toString(), maxLength: 30),
      serves: SecurityGuard.sanitize((json['serves'] ?? 'Serves 1-2').toString(), maxLength: 24),
      spiceLevel: (json['spice_level'] as num?)?.toInt() ?? 1,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 100,
    );
  }
}

class HeroAnimationModel {
  const HeroAnimationModel({
    required this.id,
    required this.tabLabel,
    required this.title,
    required this.subtitle,
    required this.startStillUrl,
    required this.buildVideoUrl,
    required this.endPlateUrl,
    required this.endPlateAlt,
    required this.revealSeconds,
    required this.objectPosition,
    required this.sortOrder,
    this.sizeLabel = '',
    this.options = const <String>[],
  });

  /// Bundled drop-build MP4s served directly from `web/videos/` for dishes
  /// whose Supabase row has not yet been updated with an explicit video URL.
  /// Any non-empty `build_video_url` configured in Supabase always takes priority.
  static const Map<String, ({String video, double revealSeconds})> _bundledVideos = {
    'burger': (video: 'videos/burger_build.mp4', revealSeconds: 6.2),
    'pizza': (video: 'videos/pizza_build.mp4', revealSeconds: 4.2),
    'shawarma': (video: 'videos/shawarma_build.mp4', revealSeconds: 6.0),
    'noodles': (video: 'videos/noodles_build.mp4', revealSeconds: 5.8),
    'fried_rice': (video: 'videos/fried_rice_build.mp4', revealSeconds: 6.2),
    'fried_chicken': (video: 'videos/fried_chicken_build.mp4', revealSeconds: 6.2),
    'milkshakes': (video: 'videos/milkshakes_build.mp4', revealSeconds: 6.2),
  };

  final String id;
  final String tabLabel;
  final String title;
  final String subtitle;
  final String startStillUrl;
  final String buildVideoUrl;
  final String endPlateUrl;
  final String endPlateAlt;
  final double revealSeconds;
  final String objectPosition;
  final int sortOrder;
  final String sizeLabel;
  final List<String> options;

  bool get hasVideo => buildVideoUrl.isNotEmpty;

  /// Every hero dish must provide either a trusted `buildVideoUrl` or a trusted
  /// `endPlateUrl`, and every non-empty media URL must pass the strict allow-list.
  bool get hasTrustedMedia =>
      (buildVideoUrl.isNotEmpty || endPlateUrl.isNotEmpty) &&
      (startStillUrl.isEmpty || SecurityGuard.isTrustedMediaUrl(startStillUrl)) &&
      (buildVideoUrl.isEmpty || SecurityGuard.isTrustedMediaUrl(buildVideoUrl)) &&
      (endPlateUrl.isEmpty || SecurityGuard.isTrustedMediaUrl(endPlateUrl));

  factory HeroAnimationModel.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    final optionsList = rawOptions is List
        ? rawOptions
            .map((e) => SecurityGuard.sanitize(e.toString(), maxLength: 36))
            .where((e) => e.isNotEmpty)
            .toList()
        : const <String>[];

    final id = (json['id'] ?? '').toString().trim();
    final rawVideo = (json['build_video_url'] ?? '').toString().trim();
    final bundled = _bundledVideos[id];
    final effectiveVideo = rawVideo.isNotEmpty ? rawVideo : (bundled?.video ?? '');
    final rawReveal = (json['reveal_seconds'] as num?)?.toDouble();
    final effectiveReveal = rawVideo.isNotEmpty
        ? (rawReveal ?? 2.0)
        : (bundled?.revealSeconds ?? rawReveal ?? 2.0);

    return HeroAnimationModel(
      id: id,
      tabLabel: SecurityGuard.sanitize((json['tab_label'] ?? '').toString(), maxLength: 24),
      title: SecurityGuard.sanitize((json['title'] ?? '').toString(), maxLength: 60),
      subtitle: SecurityGuard.sanitize((json['subtitle'] ?? '').toString(), maxLength: 140),
      startStillUrl: (json['start_still_url'] ?? '').toString().trim(),
      buildVideoUrl: effectiveVideo,
      endPlateUrl: (json['end_plate_url'] ?? '').toString().trim(),
      endPlateAlt: SecurityGuard.sanitize((json['end_plate_alt'] ?? '').toString(), maxLength: 80),
      revealSeconds: effectiveReveal,
      objectPosition: SecurityGuard.sanitize((json['object_position'] ?? '62% 50%').toString(), maxLength: 24),
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      sizeLabel: SecurityGuard.sanitize((json['size_label'] ?? '').toString(), maxLength: 40),
      options: optionsList,
    );
  }
}

class GalleryItemModel {
  const GalleryItemModel({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrl,
    required this.caption,
    required this.sortOrder,
  });

  final String id;
  final String title;
  final String category;
  final String imageUrl;
  final String caption;
  final int sortOrder;

  String get safeImageUrl =>
      SecurityGuard.isTrustedMediaUrl(imageUrl) ? imageUrl.trim() : '';

  factory GalleryItemModel.fromJson(Map<String, dynamic> json) {
    return GalleryItemModel(
      id: (json['id'] ?? '').toString(),
      title: SecurityGuard.sanitize((json['title'] ?? '').toString(), maxLength: 60),
      category: SecurityGuard.sanitize((json['category'] ?? 'Food').toString(), maxLength: 30),
      imageUrl: (json['image_url'] ?? '').toString().trim(),
      caption: SecurityGuard.sanitize((json['caption'] ?? '').toString(), maxLength: 220),
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}

class DiningPackageModel {
  const DiningPackageModel({
    required this.id,
    required this.name,
    required this.guestsLabel,
    required this.description,
    required this.features,
    required this.pricePerGuest,
    required this.imageUrl,
    required this.isMostLoved,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final String guestsLabel;
  final String description;
  final List<String> features;
  final int pricePerGuest;
  final String imageUrl;
  final bool isMostLoved;
  final int sortOrder;

  String get safeImageUrl =>
      SecurityGuard.isTrustedMediaUrl(imageUrl) ? imageUrl.trim() : '';

  factory DiningPackageModel.fromJson(Map<String, dynamic> json) {
    final rawFeatures = json['features'];
    final featureList = rawFeatures is List
        ? rawFeatures.map((e) => SecurityGuard.sanitize(e.toString(), maxLength: 80)).where((e) => e.isNotEmpty).toList()
        : <String>[];

    return DiningPackageModel(
      id: (json['id'] ?? '').toString(),
      name: SecurityGuard.sanitize((json['name'] ?? '').toString(), maxLength: 80),
      guestsLabel: SecurityGuard.sanitize((json['guests_label'] ?? '').toString(), maxLength: 40),
      description: SecurityGuard.sanitize((json['description'] ?? '').toString(), maxLength: 220),
      features: featureList,
      pricePerGuest: (json['price_per_guest'] as num?)?.toInt() ?? 0,
      imageUrl: (json['image_url'] ?? '').toString().trim(),
      isMostLoved: (json['is_most_loved'] as bool?) ?? false,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}

class StorefrontSnapshot {
  const StorefrontSnapshot({
    required this.profile,
    required this.menuItems,
    required this.heroAnimations,
    required this.galleryItems,
    required this.diningPackages,
    required this.missingTables,
  });

  final RestaurantProfile profile;
  final List<MenuItemModel> menuItems;
  final List<HeroAnimationModel> heroAnimations;
  final List<GalleryItemModel> galleryItems;
  final List<DiningPackageModel> diningPackages;
  final List<String> missingTables;
}
