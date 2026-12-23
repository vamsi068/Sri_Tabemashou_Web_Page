import 'package:flutter/foundation.dart';
import '../core/security_guard.dart';
import '../models/backend_models.dart';
import '../services/supabase_service.dart';

class CartLine {
  const CartLine({required this.item, required this.qty});
  final MenuItemModel item;
  final int qty;

  CartLine copyWith({int? qty}) => CartLine(item: item, qty: qty ?? this.qty);
}

/// Central reactive storefront state backed 100% by Supabase.
class StorefrontController extends ChangeNotifier {
  StorefrontController({SupabaseService? service})
      : _service = service ?? SupabaseService();

  final SupabaseService _service;
  final ActionRateLimiter rateLimiter = ActionRateLimiter();

  bool _isLoading = true;
  String? _errorMessage;
  RestaurantProfile _profile = RestaurantProfile.fromBackend();
  List<MenuItemModel> _menuItems = const <MenuItemModel>[];
  List<HeroAnimationModel> _heroAnimations = const <HeroAnimationModel>[];
  List<GalleryItemModel> _galleryItems = const <GalleryItemModel>[];
  List<DiningPackageModel> _diningPackages = const <DiningPackageModel>[];
  List<String> _missingTables = const <String>[];
  final Map<String, CartLine> _cart = <String, CartLine>{};

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  RestaurantProfile get profile => _profile;
  List<MenuItemModel> get menuItems => _menuItems;
  List<HeroAnimationModel> get heroAnimations => _heroAnimations;
  List<GalleryItemModel> get galleryItems => _galleryItems;
  List<DiningPackageModel> get diningPackages => _diningPackages;
  List<String> get missingTables => _missingTables;

  List<CartLine> get cartLines => _cart.values.toList();
  int get cartCount => _cart.values.fold(0, (sum, e) => sum + e.qty);
  double get cartTotal =>
      _cart.values.fold(0.0, (sum, e) => sum + e.item.price * e.qty);

  Future<void> loadAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final snapshot = await _service.fetchStorefront();
      _profile = snapshot.profile;
      _menuItems = snapshot.menuItems;
      _heroAnimations = snapshot.heroAnimations;
      _galleryItems = snapshot.galleryItems;
      _diningPackages = snapshot.diningPackages;
      _missingTables = snapshot.missingTables;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void addToCart(MenuItemModel item) {
    final existing = _cart[item.id];
    _cart[item.id] = existing != null
        ? existing.copyWith(qty: (existing.qty + 1).clamp(1, 25))
        : CartLine(item: item, qty: 1);
    notifyListeners();
  }

  void updateCartQty(String id, int delta) {
    final existing = _cart[id];
    if (existing == null) return;
    final next = existing.qty + delta;
    if (next <= 0) {
      _cart.remove(id);
    } else {
      _cart[id] = existing.copyWith(qty: next.clamp(1, 25));
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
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
    final throttleMsg = rateLimiter.checkAndRecord('reservation');
    if (throttleMsg != null) throw SupabaseApiException(throttleMsg);

    await _service.submitTableReservation(
      fullName: fullName,
      phone: phone,
      email: email,
      date: date,
      time: time,
      guests: guests,
      occasion: occasion,
      specialRequests: specialRequests,
    );
  }

  Future<void> submitGuestSuggestion({
    required String fullName,
    required String phone,
    required String email,
    required String category,
    required int rating,
    required String suggestion,
  }) async {
    final throttleMsg = rateLimiter.checkAndRecord('suggestion');
    if (throttleMsg != null) throw SupabaseApiException(throttleMsg);

    await _service.submitGuestSuggestion(
      fullName: fullName,
      phone: phone,
      email: email,
      category: category,
      rating: rating,
      suggestion: suggestion,
    );
  }

  Future<void> submitPrivateDiningBooking({
    required String fullName,
    required String contact,
    required DateTime? preferredDate,
    required String guests,
    required String packageName,
    required String notes,
  }) async {
    final throttleMsg = rateLimiter.checkAndRecord('private_dining');
    if (throttleMsg != null) throw SupabaseApiException(throttleMsg);

    await _service.submitPrivateDiningBooking(
      fullName: fullName,
      contact: contact,
      preferredDate: preferredDate,
      guests: guests,
      packageName: packageName,
      notes: notes,
    );
  }

  Future<void> submitOrder({
    required String customerName,
    required String customerPhone,
    String notes = '',
  }) async {
    if (_cart.isEmpty) {
      throw const SupabaseApiException('Your cart is empty.');
    }
    final throttleMsg = rateLimiter.checkAndRecord('order');
    if (throttleMsg != null) throw SupabaseApiException(throttleMsg);

    final payloadItems = _cart.values
        .map((line) => <String, dynamic>{
              'id': line.item.id,
              'name': line.item.name,
              'qty': line.qty,
              'unit_price': line.item.price,
            })
        .toList();

    await _service.submitFoodOrder(
      customerName: customerName,
      customerPhone: customerPhone,
      items: payloadItems,
      clientTotal: cartTotal,
      notes: notes,
    );
    clearCart();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
