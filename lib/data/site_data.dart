class ShowcaseDish {
  const ShowcaseDish({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.desc,
    required this.imageAsset,
    required this.serves,
    required this.spiceLevel,
    this.isPrimaryGrid = true,
  });

  final String id;
  final String name;
  final String category; // Japanese | Thai | Indo-Chinese
  final int price;
  final String desc;
  final String imageAsset;
  final String serves;
  final int spiceLevel; // 1..3
  final bool isPrimaryGrid;
}

const showcaseDishes = <ShowcaseDish>[
  ShowcaseDish(
    id: 'salmon_nigiri',
    name: 'Salmon Nigiri Set (8 pcs)',
    category: 'Japanese',
    price: 649,
    desc: 'Fresh Norwegian salmon, sushi rice, wasabi, nikiri glaze.',
    imageAsset: 'assets/pages/menu_1_salmon_nigiri.png',
    serves: 'Serves 1-2',
    spiceLevel: 1,
  ),
  ShowcaseDish(
    id: 'tonkotsu_ramen',
    name: 'Sri Tonkotsu Ramen',
    category: 'Japanese',
    price: 549,
    desc: 'Rich 12-hour broth, seared chashu, ajitama egg, nori, spring onion.',
    imageAsset: 'assets/pages/menu_2_tonkotsu_ramen.png',
    serves: 'Serves 1-2',
    spiceLevel: 1,
  ),
  ShowcaseDish(
    id: 'chicken_momos',
    name: 'Steamed Chicken Momos (6 pcs)',
    category: 'Indo-Chinese',
    price: 349,
    desc: 'Hand-pleated, ginger-scallion filling, fiery red chutney.',
    imageAsset: 'assets/pages/menu_3_chicken_momos.png',
    serves: 'Serves 1-2',
    spiceLevel: 2,
  ),
  ShowcaseDish(
    id: 'pad_thai_prawn',
    name: 'Signature Pad Thai Prawn',
    category: 'Thai',
    price: 449,
    desc: 'Wok-tossed rice noodles, tamarind, egg, prawn, crushed peanut.',
    imageAsset: 'assets/pages/menu_4_pad_thai.png',
    serves: 'Serves 1-2',
    spiceLevel: 1,
  ),
  ShowcaseDish(
    id: 'dragon_eel_roll',
    name: 'Dragon Eel Roll (8 pcs)',
    category: 'Japanese',
    price: 599,
    desc: 'Grilled eel, avocado, cucumber, tobiko, eel glaze, sesame.',
    imageAsset: 'assets/pages/menu_5_dragon_eel.png',
    serves: 'Serves 1-2',
    spiceLevel: 1,
  ),
  ShowcaseDish(
    id: 'wok_hakka_noodles',
    name: 'Wok Hakka Noodles',
    category: 'Indo-Chinese',
    price: 399,
    desc: 'Smoky wok noodles, crunchy vegetables, garlic-chilli oil.',
    imageAsset: 'assets/pages/menu_6_hakka_noodles.png',
    serves: 'Serves 1-2',
    spiceLevel: 2,
  ),
  // Extra dishes revealed when toggling "View Full Menu" or filtering Thai
  ShowcaseDish(
    id: 'thai_green_curry',
    name: 'Thai Green Curry',
    category: 'Thai',
    price: 499,
    desc: 'Coconut green curry, Thai basil, bamboo shoot & jasmine rice.',
    imageAsset: 'assets/menu/green_curry.png',
    serves: 'Serves 2',
    spiceLevel: 2,
    isPrimaryGrid: false,
  ),
  ShowcaseDish(
    id: 'dum_biryani',
    name: 'Royal Dum Biryani',
    category: 'Indo-Chinese',
    price: 499,
    desc: 'Fragrant saffron-layered dum biryani with fresh mint & raita.',
    imageAsset: 'assets/menu/biryani.png',
    serves: 'Serves 2',
    spiceLevel: 2,
    isPrimaryGrid: false,
  ),
  ShowcaseDish(
    id: 'virgin_mojito',
    name: 'Yuzu Mint Mojito',
    category: 'Thai',
    price: 199,
    desc: 'Chilled crushed mint, fresh lime & sparkling soda refresher.',
    imageAsset: 'assets/menu/mojito.png',
    serves: 'Serves 1',
    spiceLevel: 0,
    isPrimaryGrid: false,
  ),
];

class GalleryItem {
  const GalleryItem({
    required this.id,
    required this.title,
    required this.category, // Food | Interiors | Craft | Moments
    required this.asset,
    required this.row,
    required this.flex,
    required this.caption,
  });

  final String id;
  final String title;
  final String category;
  final String asset;
  final int row;
  final int flex;
  final String caption;
}

const galleryItems = <GalleryItem>[
  // Row 1 (3 cards)
  GalleryItem(
    id: 'g1',
    title: 'Signature Ramen',
    category: 'Food',
    asset: 'assets/pages/gallery_1_ramen.png',
    row: 1,
    flex: 32,
    caption: 'Slow-simmered 12-hour broth lifted hot with hand-pulled wheat noodles.',
  ),
  GalleryItem(
    id: 'g2',
    title: 'Ramen & Sushi Signature',
    category: 'Food',
    asset: 'assets/pages/gallery_2_sushi_platter.png',
    row: 1,
    flex: 48,
    caption: 'Hand-pressed salmon, tuna & ebi nigiri plated over dark basalt slate.',
  ),
  GalleryItem(
    id: 'g3',
    title: 'The Dining Room',
    category: 'Interiors',
    asset: 'assets/pages/gallery_3_dining_room.png',
    row: 1,
    flex: 34,
    caption: 'Warm brass pendant lighting, emerald velvet seating & botanical arches.',
  ),
  // Row 2 (4 cards)
  GalleryItem(
    id: 'g4',
    title: "Chef's Craft",
    category: 'Craft',
    asset: 'assets/pages/gallery_4_chef_craft.png',
    row: 2,
    flex: 36,
    caption: 'Every plate finished by hand at our open pass before reaching your table.',
  ),
  GalleryItem(
    id: 'g5',
    title: 'Fresh Nigiri',
    category: 'Food',
    asset: 'assets/pages/gallery_5_fresh_nigiri.png',
    row: 2,
    flex: 20,
    caption: 'Daily sashimi-grade Norwegian salmon brushed with house nikiri.',
  ),
  GalleryItem(
    id: 'g6',
    title: 'An Evening at Tabemashou',
    category: 'Moments',
    asset: 'assets/pages/gallery_6_evening.png',
    row: 2,
    flex: 30,
    caption: 'Candlelit dinners, warm tea service and unhurried conversation.',
  ),
  GalleryItem(
    id: 'g7',
    title: 'Signature Pour',
    category: 'Moments',
    asset: 'assets/pages/gallery_7_signature_pour.png',
    row: 2,
    flex: 20,
    caption: 'Handcrafted botanical coolers with rosemary, fresh lime & chili.',
  ),
  // Row 3 (4 cards)
  GalleryItem(
    id: 'g8',
    title: 'At the Table',
    category: 'Moments',
    asset: 'assets/pages/gallery_8_at_table.png',
    row: 3,
    flex: 36,
    caption: 'Shared platters designed for gathering around one table.',
  ),
  GalleryItem(
    id: 'g9',
    title: 'From Our Kitchen',
    category: 'Craft',
    asset: 'assets/pages/gallery_9_from_kitchen.png',
    row: 3,
    flex: 20,
    caption: 'Ladling aromatic golden broth over wok-kissed aromatics.',
  ),
  GalleryItem(
    id: 'g10',
    title: 'Private Dining',
    category: 'Interiors',
    asset: 'assets/pages/gallery_10_private_dining.png',
    row: 3,
    flex: 22,
    caption: 'Serene candlelit salon seating tailored for milestone evenings.',
  ),
  GalleryItem(
    id: 'g11',
    title: 'Plated to Perfection',
    category: 'Craft',
    asset: 'assets/pages/gallery_11_plated.png',
    row: 3,
    flex: 28,
    caption: 'Crispy pan-seared mains accented with edible flowers and reduction glaze.',
  ),
];

class DiningPackage {
  const DiningPackage({
    required this.id,
    required this.name,
    required this.guestsLabel,
    required this.desc,
    required this.features,
    required this.pricePerGuest,
    required this.imageAsset,
    this.isMostLoved = false,
  });

  final String id;
  final String name;
  final String guestsLabel;
  final String desc;
  final List<String> features;
  final String pricePerGuest;
  final String imageAsset;
  final bool isMostLoved;
}

const diningPackages = <DiningPackage>[
  DiningPackage(
    id: 'intimate',
    name: 'The Intimate (8–16 Guests)',
    guestsLabel: 'For 8 – 16 Guests',
    desc: 'A cosy private salon for family gatherings and close celebrations.',
    features: [
      '3-Course Signature Menu',
      'Welcome Drink',
      'Private Host & AV',
    ],
    pricePerGuest: '₹1,490',
    imageAsset: 'assets/pages/pkg_1_intimate.png',
  ),
  DiningPackage(
    id: 'celebration',
    name: 'The Celebration (16–30 Guests)',
    guestsLabel: 'For 16 – 30 Guests',
    desc: 'Perfect for birthdays, anniversaries and milestone celebrations.',
    features: [
      '4-Course Curated Menu',
      'Signature Ramen & Sushi Platter',
      'Decor & Floral Setup',
      'Complimentary Cake',
    ],
    pricePerGuest: '₹1,990',
    imageAsset: 'assets/pages/pkg_2_celebration.png',
    isMostLoved: true,
  ),
  DiningPackage(
    id: 'corporate',
    name: 'The Corporate (20–40 Guests)',
    guestsLabel: 'For 20 – 40 Guests',
    desc: 'Refined evenings for corporate dining, launches and executive hosting.',
    features: [
      'Bespoke Multi-Cuisine Menu',
      'Premium Drinks Package',
      'Projector & Sound System',
      'Dedicated Event Manager',
    ],
    pricePerGuest: '₹2,490',
    imageAsset: 'assets/pages/pkg_3_corporate.png',
  ),
];
