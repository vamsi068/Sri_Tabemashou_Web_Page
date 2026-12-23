import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/supabase_config.dart';
import '../core/security_guard.dart';
import '../models/backend_models.dart';

class SupabaseApiException implements Exception {
  const SupabaseApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Hardened PostgREST client for Supabase (`sb_publishable_` key protocol).
///
/// - Enforces HTTPS-only requests via [SupabaseConfig.buildTableUri].
/// - Uses `apikey` header only (official Supabase protocol for `sb_publishable_` keys).
/// - Uses `Prefer: return=minimal` on writes so write-only RLS tables never leak rows.
/// - Never fetches sensitive/private columns from `restaurants`.
class SupabaseService {
  SupabaseService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 12);

  Map<String, String> get _readHeaders => const <String, String>{
        'apikey': SupabaseConfig.publishableKey,
        'Accept': 'application/json',
      };

  Map<String, String> get _writeHeaders => const <String, String>{
        'apikey': SupabaseConfig.publishableKey,
        'Content-Type': 'application/json',
        'Prefer': 'return=minimal',
      };

  Future<List<Map<String, dynamic>>?> _getRows(
    String table,
    Map<String, String> query, {
    required List<String> missingTables,
  }) async {
    final uri = SupabaseConfig.buildTableUri(table, query);
    final res = await _client.get(uri, headers: _readHeaders).timeout(_timeout);

    if (res.statusCode == 404) {
      missingTables.add(table);
      return null;
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw SupabaseApiException(
        'Failed to load $table (HTTP ${res.statusCode}).',
        statusCode: res.statusCode,
      );
    }

    final decoded = jsonDecode(utf8.decode(res.bodyBytes));
    if (decoded is! List) return <Map<String, dynamic>>[];
    return decoded.whereType<Map<String, dynamic>>().toList();
  }

  /// Preferred hero drop-build showcase order so the tab sequence stays
  /// consistent even before `sort_order` updates are re-run in Supabase.
  static const List<String> _heroShowcaseOrder = <String>[
    'burger',
    'sandwich',
    'pizza',
    'shawarma',
    'noodles',
    'fried_rice',
    'chicken',
    'dumplings',
    'fried_chicken',
    'falooda',
    'milkshakes',
    'thickshakes',
    'bibimbap',
    'mojitos',
  ];

  int _heroOrderRank(HeroAnimationModel item) {
    final idx = _heroShowcaseOrder.indexOf(item.id.toLowerCase());
    return idx >= 0 ? idx : (_heroShowcaseOrder.length + item.sortOrder);
  }

  /// Fetches all live storefront data from Supabase in parallel.
  Future<StorefrontSnapshot> fetchStorefront() async {
    final missingTables = <String>[];

    final results = await Future.wait<List<Map<String, dynamic>>?>([
      _getRows(
        'site_settings',
        const {'select': '*', 'is_active': 'eq.true', 'limit': '1'},
        missingTables: missingTables,
      ),
      _fetchSafeRestaurantProfile(missingTables),
      _getRows(
        'menu_items',
        const {
          'select': 'id,name,rating,review_count,price,description,image_url,is_veg,category,is_available,is_bestseller,badge,serves,spice_level,sort_order',
          'is_available': 'eq.true',
          'order': 'sort_order.asc,created_at.desc',
        },
        missingTables: missingTables,
      ).catchError((_) => _getRows(
            'menu_items',
            const {
              'select': 'id,name,rating,review_count,price,description,image_url,is_veg,category,is_available',
              'is_available': 'eq.true',
              'order': 'created_at.desc',
            },
            missingTables: missingTables,
          )),
      _getRows(
        'hero_animations',
        const {
          'select': '*',
          'is_active': 'eq.true',
          'order': 'sort_order.asc',
        },
        missingTables: missingTables,
      ),
      _getRows(
        'gallery_items',
        const {
          'select': '*',
          'is_active': 'eq.true',
          'order': 'sort_order.asc',
        },
        missingTables: missingTables,
      ),
      _getRows(
        'dining_packages',
        const {
          'select': '*',
          'is_active': 'eq.true',
          'order': 'sort_order.asc',
        },
        missingTables: missingTables,
      ),
    ]);

    final settingsRow = (results[0] != null && results[0]!.isNotEmpty) ? results[0]!.first : null;
    final restaurantRow = (results[1] != null && results[1]!.isNotEmpty) ? results[1]!.first : null;

    final menuRows = results[2] ?? const <Map<String, dynamic>>[];
    final heroRows = results[3] ?? const <Map<String, dynamic>>[];
    final galleryRows = results[4] ?? const <Map<String, dynamic>>[];
    final packageRows = results[5] ?? const <Map<String, dynamic>>[];

    final sortedHeroAnimations = heroRows
        .map(HeroAnimationModel.fromJson)
        .where((h) => h.hasTrustedMedia)
        .toList()
      ..sort((a, b) {
        final rankCompare = _heroOrderRank(a).compareTo(_heroOrderRank(b));
        return rankCompare != 0 ? rankCompare : a.sortOrder.compareTo(b.sortOrder);
      });

    return StorefrontSnapshot(
      profile: RestaurantProfile.fromBackend(
        settings: settingsRow,
        restaurant: restaurantRow,
      ),
      menuItems: menuRows.map(MenuItemModel.fromJson).toList(),
      heroAnimations: sortedHeroAnimations,
      galleryItems: galleryRows.map(GalleryItemModel.fromJson).toList(),
      diningPackages: packageRows.map(DiningPackageModel.fromJson).toList(),
      missingTables: missingTables,
    );
  }

  /// Prefers the hardened `public_restaurant_profile` view; falls back to selecting
  /// ONLY safe public columns on `restaurants` if the view does not exist yet.
  Future<List<Map<String, dynamic>>?> _fetchSafeRestaurantProfile(
    List<String> missingTables,
  ) async {
    final viewRows = await _getRows(
      'public_restaurant_profile',
      const {'select': '*', 'limit': '1'},
      missingTables: <String>[],
    );
    if (viewRows != null) return viewRows;

    try {
      return await _getRows(
        'restaurants',
        const {
          'select': 'id,name,cuisines,rating,location,delivery_time,cost_for_two,image_url,is_open',
          'limit': '1',
        },
        missingTables: missingTables,
      );
    } on SupabaseApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) return null;
      rethrow;
    }
  }

  Future<void> _postRecord(String table, Map<String, dynamic> payload) async {
    final uri = SupabaseConfig.buildTableUri(table);
    final res = await _client
        .post(uri, headers: _writeHeaders, body: jsonEncode(payload))
        .timeout(_timeout);

    if (res.statusCode == 404) {
      throw SupabaseApiException(
        'Table "$table" is not set up in Supabase yet. Run supabase/security_firewall_and_schema.sql first.',
        statusCode: 404,
      );
    }
    if (res.statusCode < 200 || res.statusCode >= 300) {
      String detail = 'Unable to submit request (HTTP ${res.statusCode}).';
      try {
        final err = jsonDecode(utf8.decode(res.bodyBytes));
        if (err is Map && err['message'] is String) {
          detail = SecurityGuard.sanitize(err['message'] as String, maxLength: 160);
        }
      } catch (_) {}
      throw SupabaseApiException(detail, statusCode: res.statusCode);
    }
  }

  Future<void> submitTableReservation({
    required String fullName,
    required String phone,
    required String email,
    required DateTime date,
    required String time,
    required String guests,
    required String occasion,
    required String specialRequests,
  }) async {
    final isoDate =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    await _postRecord('table_reservations', {
      'full_name': SecurityGuard.sanitize(fullName, maxLength: 80),
      'phone': SecurityGuard.sanitize(phone, maxLength: 20),
      'email': SecurityGuard.sanitize(email, maxLength: 120).toLowerCase(),
      'reservation_date': isoDate,
      'reservation_time': SecurityGuard.sanitize(time, maxLength: 20),
      'guests': SecurityGuard.sanitize(guests, maxLength: 30),
      'occasion': SecurityGuard.sanitize(occasion, maxLength: 60),
      'special_requests': SecurityGuard.sanitize(specialRequests, maxLength: 400),
      'status': 'pending',
    });
  }

  Future<void> submitGuestSuggestion({
    required String fullName,
    required String phone,
    required String email,
    required String category,
    required int rating,
    required String suggestion,
  }) async {
    await _postRecord('guest_suggestions', {
      'full_name': SecurityGuard.sanitize(fullName, maxLength: 80),
      'phone': SecurityGuard.sanitize(phone, maxLength: 20),
      'email': SecurityGuard.sanitize(email, maxLength: 120).toLowerCase(),
      'category': SecurityGuard.sanitize(category, maxLength: 40),
      'rating': rating.clamp(1, 5),
      'suggestion': SecurityGuard.sanitize(suggestion, maxLength: 1000),
      'status': 'pending',
    });
  }

  Future<void> submitPrivateDiningBooking({
    required String fullName,
    required String contact,
    required DateTime? preferredDate,
    required String guests,
    required String packageName,
    required String notes,
  }) async {
    String? isoDate;
    if (preferredDate != null) {
      isoDate =
          '${preferredDate.year.toString().padLeft(4, '0')}-${preferredDate.month.toString().padLeft(2, '0')}-${preferredDate.day.toString().padLeft(2, '0')}';
    }

    await _postRecord('private_dining_bookings', {
      'full_name': SecurityGuard.sanitize(fullName, maxLength: 80),
      'contact': SecurityGuard.sanitize(contact, maxLength: 100),
      'preferred_date': ?isoDate,
      'guests': SecurityGuard.sanitize(guests, maxLength: 40),
      'package_name': SecurityGuard.sanitize(packageName, maxLength: 100),
      'notes': SecurityGuard.sanitize(notes, maxLength: 500),
      'status': 'pending',
    });
  }

  Future<void> submitFoodOrder({
    required String customerName,
    required String customerPhone,
    required List<Map<String, dynamic>> items,
    required double clientTotal,
    String notes = '',
  }) async {
    await _postRecord('food_orders', {
      'customer_name': SecurityGuard.sanitize(customerName, maxLength: 80),
      'customer_phone': SecurityGuard.sanitize(customerPhone, maxLength: 20),
      'items': items,
      'total_amount': clientTotal,
      'notes': SecurityGuard.sanitize(notes, maxLength: 300),
      'status': 'pending',
    });
  }

  void dispose() => _client.close();
}
