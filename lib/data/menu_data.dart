class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.shortTitle,
    required this.category,
    required this.filterKey,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.desc,
    required this.imageAsset,
    this.isBestseller = false,
    this.isHouseFavourite = false,
  });

  final String id;
  final String name;
  final String shortTitle;
  final String category;
  final String filterKey;
  final int price;
  final double rating;
  final String reviews;
  final String desc;
  final String imageAsset;
  final bool isBestseller;
  final bool isHouseFavourite;
}

const menuItems = <MenuItem>[
  MenuItem(
    id: 'sushi',
    name: 'Salmon Sushi',
    shortTitle: 'Sushi',
    category: 'Japanese',
    filterKey: 'Sushi',
    price: 649,
    rating: 4.9,
    reviews: '320+',
    desc: 'Fresh salmon, tuna & avocado rolls with house nikiri.',
    imageAsset: 'assets/menu/sushi.png',
    isBestseller: true,
    isHouseFavourite: true,
  ),
  MenuItem(
    id: 'ramen',
    name: 'Chicken Ramen',
    shortTitle: 'Ramen',
    category: 'Japanese',
    filterKey: 'Ramen',
    price: 549,
    rating: 4.8,
    reviews: '410+',
    desc: 'Slow-brewed broth, ajitama egg, chashu & spring onion.',
    imageAsset: 'assets/menu/ramen.png',
    isHouseFavourite: true,
  ),
  MenuItem(
    id: 'momos',
    name: 'Steamed Momos',
    shortTitle: 'Momos',
    category: 'Indo-Chinese',
    filterKey: 'Momos',
    price: 349,
    rating: 4.7,
    reviews: '285+',
    desc: 'Juicy steamed dumplings with fiery red chutney.',
    imageAsset: 'assets/menu/momos.png',
    isHouseFavourite: true,
  ),
  MenuItem(
    id: 'noodles',
    name: 'Hakka Noodles',
    shortTitle: 'Noodles',
    category: 'Indo-Chinese',
    filterKey: 'Noodles',
    price: 449,
    rating: 4.8,
    reviews: '360+',
    desc: 'Wok-tossed noodles with exotic veggies & prawns.',
    imageAsset: 'assets/menu/noodles.png',
    isHouseFavourite: true,
  ),
  MenuItem(
    id: 'biryani',
    name: 'Chicken Biryani',
    shortTitle: 'Biryani',
    category: 'Indo-Chinese',
    filterKey: 'Biryani',
    price: 499,
    rating: 4.9,
    reviews: '520+',
    desc: 'Fragrant dum biryani with saffron, mint & raita.',
    imageAsset: 'assets/menu/biryani.png',
    isHouseFavourite: true,
  ),
  MenuItem(
    id: 'green_curry',
    name: 'Thai Green Curry',
    shortTitle: 'Green Curry',
    category: 'Thai',
    filterKey: 'Thai',
    price: 499,
    rating: 4.9,
    reviews: '240+',
    desc: 'Coconut green curry, Thai basil, bamboo shoot & jasmine rice.',
    imageAsset: 'assets/menu/green_curry.png',
  ),
  MenuItem(
    id: 'pad_thai',
    name: 'Pad Thai Noodles',
    shortTitle: 'Pad Thai',
    category: 'Thai',
    filterKey: 'Noodles',
    price: 449,
    rating: 4.8,
    reviews: '310+',
    desc: 'Tamarind wok noodles, peanuts, chives & fresh lime.',
    imageAsset: 'assets/menu/pad_thai.png',
  ),
  MenuItem(
    id: 'mojito',
    name: 'Virgin Mojito',
    shortTitle: 'Virgin Mojito',
    category: 'Beverages',
    filterKey: 'Beverages',
    price: 199,
    rating: 4.9,
    reviews: '190+',
    desc: 'Fresh muddled mint, lime & sparkling soda, served chilled.',
    imageAsset: 'assets/menu/mojito.png',
  ),
];
