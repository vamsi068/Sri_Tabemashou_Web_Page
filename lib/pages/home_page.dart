import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/security_guard.dart';
import '../state/storefront_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_ornaments.dart';
import '../widgets/hero_section.dart';
import '../widgets/menu_section.dart';
import '../widgets/safe_media_image.dart';
import 'about_page.dart';
import 'contact_page.dart';
import 'gallery_page.dart';
import 'menus_page.dart';
import 'private_dining_page.dart';

enum AppTab {
  home('Home'),
  about('About'),
  menus('Menus'),
  gallery('Gallery'),
  privateDining('Private Dining'),
  contact('Contact');

  const AppTab(this.label);
  final String label;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.controller});

  final StorefrontController? controller;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  late final StorefrontController _storefront;
  late final bool _ownsController;

  AppTab _activeTab = AppTab.home;
  bool _showSearch = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _storefront = widget.controller ?? StorefrontController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _storefront.loadAll();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    if (_ownsController) {
      _storefront.dispose();
    }
    super.dispose();
  }

  void _navigateTo(AppTab tab) {
    setState(() => _activeTab = tab);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _openCheckoutDialog() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    var submitting = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: AppColors.cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: AppColors.border),
          ),
          title: Text('Place Your Order', style: AppText.display(22, color: AppColors.green)),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${_storefront.cartCount} item(s)  •  Total ₹${_storefront.cartTotal.toStringAsFixed(0)} (server-verified)',
                  style: AppText.body(13, color: AppColors.goldDark, weight: FontWeight.w600),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: _dialogInput('Full Name *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: _dialogInput('Phone Number * (+91)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: _dialogInput('Spice / delivery notes (optional)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.green),
              onPressed: submitting
                  ? null
                  : () async {
                      final err = SecurityGuard.validateName(nameCtrl.text) ??
                          SecurityGuard.validatePhone(phoneCtrl.text);
                      if (err != null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(err), backgroundColor: AppColors.green),
                        );
                        return;
                      }
                      setModalState(() => submitting = true);
                      try {
                        await _storefront.submitOrder(
                          customerName: nameCtrl.text,
                          customerPhone: phoneCtrl.text,
                          notes: notesCtrl.text,
                        );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Order submitted securely to Supabase!'),
                            backgroundColor: AppColors.green,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(e.toString()),
                            backgroundColor: const Color(0xFF8B2E2E),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      } finally {
                        if (ctx.mounted) setModalState(() => submitting = false);
                      }
                    },
              child: submitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Confirm Order →'),
            ),
          ],
        ),
      ),
    );

    nameCtrl.dispose();
    phoneCtrl.dispose();
    notesCtrl.dispose();
  }

  InputDecoration _dialogInput(String label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.cardBg,
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 980;

    return ListenableBuilder(
      listenable: _storefront,
      builder: (context, _) {
        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.heroBg,
          drawer: _buildNavDrawer(),
          endDrawer: _buildCartDrawer(),
          body: Column(
            children: [
              _buildStickyHeader(width, isCompact),
              if (_showSearch) _buildSearchBar(),
              if (_storefront.errorMessage != null) _buildErrorBanner(),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: KeyedSubtree(
                      key: ValueKey(_activeTab),
                      child: _buildActivePage(isCompact),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      width: double.infinity,
      color: const Color(0xFF7B241C),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              _storefront.errorMessage ?? 'Unable to reach Supabase backend.',
              style: AppText.body(12, color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          TextButton(
            onPressed: _storefront.loadAll,
            style: TextButton.styleFrom(foregroundColor: AppColors.goldLight),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildActivePage(bool isCompact) {
    switch (_activeTab) {
      case AppTab.home:
        return Column(
          children: [
            HeroSection(
              profile: _storefront.profile,
              animations: _storefront.heroAnimations,
              isLoading: _storefront.isLoading,
              onExploreMenu: () => _navigateTo(AppTab.menus),
              onBookTable: () => _navigateTo(AppTab.privateDining),
            ),
            MenuSection(
              items: _storefront.menuItems,
              isLoading: _storefront.isLoading,
              searchQuery: _searchQuery,
              onAddToCart: _storefront.addToCart,
              onRefresh: _storefront.loadAll,
            ),
            _buildFooter(isCompact),
          ],
        );
      case AppTab.about:
        return Column(
          children: [
            AboutPage(
              profile: _storefront.profile,
              dishCount: _storefront.menuItems.length,
              onExploreMenus: () => _navigateTo(AppTab.menus),
              onGoToGallery: () => _navigateTo(AppTab.gallery),
            ),
            _buildFooter(isCompact),
          ],
        );
      case AppTab.menus:
        return Column(
          children: [
            MenusPage(
              profile: _storefront.profile,
              items: _storefront.menuItems,
              isLoading: _storefront.isLoading,
              searchQuery: _searchQuery,
              onAddDish: _storefront.addToCart,
              onRefresh: _storefront.loadAll,
            ),
            _buildFooter(isCompact),
          ],
        );
      case AppTab.gallery:
        return GalleryPage(
          profile: _storefront.profile,
          items: _storefront.galleryItems,
          isLoading: _storefront.isLoading,
          onReserveTable: () => _navigateTo(AppTab.contact),
          onViewMenus: () => _navigateTo(AppTab.menus),
        );
      case AppTab.privateDining:
        return Column(
          children: [
            PrivateDiningPage(controller: _storefront),
            _buildFooter(isCompact),
          ],
        );
      case AppTab.contact:
        return ContactPage(controller: _storefront);
    }
  }

  Widget _buildStickyHeader(double width, bool isCompact) {
    final padX = isCompact ? 16.0 : (width > 1360 ? 52.0 : 28.0);
    final p = _storefront.profile;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: padX,
            vertical: isCompact ? 10 : 12,
          ),
          decoration: BoxDecoration(
            color: AppColors.headerBg.withValues(alpha: 0.95),
            border: const Border(
              bottom: BorderSide(color: AppColors.border, width: 1),
            ),
          ),
          child: Row(
            children: [
              InkWell(
                onTap: () => _navigateTo(AppTab.home),
                borderRadius: BorderRadius.circular(12),
                child: TabemashouLogo(compact: isCompact),
              ),

              if (!isCompact)
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final tab in AppTab.values) _navItem(tab),
                        ],
                      ),
                    ),
                  ),
                )
              else
                const Spacer(),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isCompact)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4, right: 42),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 12,
                            color: AppColors.goldDark,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${p.city}  |  Est. ${p.establishedYear}',
                            style: AppText.body(
                              11,
                              color: AppColors.body,
                              weight: FontWeight.w500,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Search Menu',
                        onPressed: () {
                          setState(() {
                            _showSearch = !_showSearch;
                            if (!_showSearch) {
                              _searchController.clear();
                              _searchQuery = '';
                            }
                          });
                        },
                        icon: Icon(
                          _showSearch ? Icons.close_rounded : Icons.search_rounded,
                          size: 20,
                          color: AppColors.green,
                        ),
                      ),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            tooltip: 'View Cart',
                            onPressed: () =>
                                _scaffoldKey.currentState?.openEndDrawer(),
                            icon: const Icon(
                              Icons.shopping_bag_outlined,
                              size: 21,
                              color: AppColors.green,
                            ),
                          ),
                          Positioned(
                            right: 5,
                            top: 5,
                            child: IgnorePointer(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.gold,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${_storefront.cartCount}',
                                  style: AppText.body(
                                    10,
                                    color: Colors.white,
                                    weight: FontWeight.w700,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 6),
                      if (!isCompact)
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                              side: BorderSide(
                                color: AppColors.gold.withValues(alpha: 0.45),
                              ),
                            ),
                          ),
                          onPressed: () => _navigateTo(AppTab.contact),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Text(
                                'Reserve a Table',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 15,
                                color: AppColors.goldLight,
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: 'Navigation Menu',
                        onPressed: () =>
                            _scaffoldKey.currentState?.openDrawer(),
                        icon: const Icon(
                          Icons.menu_rounded,
                          color: AppColors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(AppTab tab) {
    final active = _activeTab == tab;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11),
      child: InkWell(
        onTap: () => _navigateTo(tab),
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tab.label,
                style: AppText.body(
                  13.5,
                  color: active ? AppColors.green : AppColors.body,
                  weight: active ? FontWeight.w600 : FontWeight.w500,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                height: 1.8,
                width: active ? 28 : 0,
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      width: double.infinity,
      color: AppColors.cardBg,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: TextField(
            controller: _searchController,
            autofocus: true,
            onChanged: (v) {
              setState(() => _searchQuery = SecurityGuard.sanitize(v, maxLength: 60));
              if (v.trim().isNotEmpty &&
                  _activeTab != AppTab.menus &&
                  _activeTab != AppTab.home) {
                _navigateTo(AppTab.menus);
              }
            },
            decoration: InputDecoration(
              hintText: 'Search live Supabase menu…',
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.goldDark),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                      icon: const Icon(Icons.clear_rounded, size: 18),
                    )
                  : null,
              filled: true,
              fillColor: AppColors.cream,
              contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(999),
                borderSide: const BorderSide(color: AppColors.gold),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(bool isCompact) {
    final p = _storefront.profile;
    return Container(
      width: double.infinity,
      color: AppColors.greenDeep,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 24 : 56,
        vertical: 38,
      ),
      child: Wrap(
        spacing: 48,
        runSpacing: 24,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.brandName,
                style: AppText.display(20, color: AppColors.goldLight),
              ),
              const SizedBox(height: 8),
              Text(
                '${p.tagline.isNotEmpty ? "${p.tagline}\n" : ""}Powered by Supabase with RLS Security Firewall.',
                style: AppText.body(13, color: const Color(0xFFCBD5C0), height: 1.7),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Explore', style: AppText.display(17, color: AppColors.goldLight)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 18,
                runSpacing: 6,
                children: [
                  for (final tab in AppTab.values)
                    InkWell(
                      onTap: () => _navigateTo(tab),
                      child: Text(
                        tab.label,
                        style: AppText.body(13, color: const Color(0xFFCBD5C0)),
                      ),
                    ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Visit', style: AppText.display(17, color: AppColors.goldLight)),
              const SizedBox(height: 8),
              Text(
                '${p.address.isNotEmpty ? p.address : p.city}\n${p.openHours}',
                style: AppText.body(13, color: const Color(0xFFCBD5C0), height: 1.7),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavDrawer() {
    return Drawer(
      backgroundColor: AppColors.cream,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TabemashouLogo(compact: true),
              const SizedBox(height: 22),
              const Divider(color: AppColors.border),
              for (final tab in AppTab.values)
                ListTile(
                  selected: _activeTab == tab,
                  selectedTileColor: AppColors.green.withValues(alpha: 0.08),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  title: Text(
                    tab.label,
                    style: AppText.display(
                      20,
                      color: _activeTab == tab ? AppColors.green : AppColors.body,
                    ),
                  ),
                  trailing: _activeTab == tab
                      ? const Icon(Icons.arrow_forward_rounded, size: 18, color: AppColors.goldDark)
                      : null,
                  onTap: () {
                    Navigator.of(context).pop();
                    _navigateTo(tab);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartDrawer() {
    final lines = _storefront.cartLines;
    return Drawer(
      backgroundColor: AppColors.cream,
      width: 360,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Your Order', style: AppText.display(26, color: AppColors.green)),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: AppColors.green),
                  ),
                ],
              ),
              const Divider(color: AppColors.border),
              const SizedBox(height: 8),
              Expanded(
                child: lines.isEmpty
                    ? Center(
                        child: Text(
                          'Your cart is empty.\nExplore our live menu to add dishes.',
                          style: AppText.body(14, color: AppColors.muted),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView(
                        children: [
                          for (final line in lines) _buildCartRow(line),
                        ],
                      ),
              ),
              const Divider(color: AppColors.border),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: AppText.body(15, color: AppColors.body, weight: FontWeight.w600),
                  ),
                  Text(
                    '₹${_storefront.cartTotal.toStringAsFixed(0)}',
                    style: AppText.display(24, color: AppColors.green),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  onPressed: lines.isEmpty
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          _openCheckoutDialog();
                        },
                  child: const Text('Place Order Securely  →'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartRow(CartLine line) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SafeMediaImage(
              url: line.item.safeImageUrl,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.item.name, style: AppText.display(15, color: AppColors.green)),
                Text(
                  line.item.formattedPrice,
                  style: AppText.body(12.5, color: AppColors.goldDark, weight: FontWeight.w600),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _storefront.updateCartQty(line.item.id, -1),
            icon: const Icon(Icons.remove_circle_outline, size: 19, color: AppColors.green),
          ),
          Text('${line.qty}', style: AppText.body(13.5, color: AppColors.ink, weight: FontWeight.w700)),
          IconButton(
            onPressed: () => _storefront.updateCartQty(line.item.id, 1),
            icon: const Icon(Icons.add_circle_outline, size: 19, color: AppColors.green),
          ),
        ],
      ),
    );
  }
}
