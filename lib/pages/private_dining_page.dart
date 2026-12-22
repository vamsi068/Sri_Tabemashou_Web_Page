import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/security_guard.dart';
import '../models/backend_models.dart';
import '../state/storefront_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_ornaments.dart';
import '../widgets/safe_media_image.dart';
import '../widgets/tilt_card.dart';

/// 100% Supabase-backed Private Dining Page:
/// Reads live packages from `dining_packages` and submits validated enquiries
/// directly to `private_dining_bookings` (write-only RLS).
class PrivateDiningPage extends StatefulWidget {
  const PrivateDiningPage({
    super.key,
    required this.controller,
  });

  final StorefrontController controller;

  @override
  State<PrivateDiningPage> createState() => _PrivateDiningPageState();
}

class _PrivateDiningPageState extends State<PrivateDiningPage> {
  final _packagesKey = GlobalKey();
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  DateTime? _preferredDate;
  String _guests = '16 – 30 Guests';
  String? _selectedPackage;
  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _preferredDate ?? now.add(const Duration(days: 3)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _preferredDate = picked);
  }

  static const List<String> _guestOptions = <String>[
    '8 – 16 Guests',
    '16 – 30 Guests',
    '20 – 40 Guests',
  ];

  void _selectPackage(DiningPackageModel pkg) {
    setState(() {
      _selectedPackage = pkg.name;
      final normalized = pkg.guestsLabel.replaceFirst('For ', '').trim();
      if (_guestOptions.contains(normalized)) {
        _guests = normalized;
      } else if (pkg.id == 'intimate') {
        _guests = _guestOptions[0];
      } else if (pkg.id == 'celebration') {
        _guests = _guestOptions[1];
      } else if (pkg.id == 'corporate') {
        _guests = _guestOptions[2];
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected ${pkg.name}'),
        backgroundColor: AppColors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1400),
      ),
    );
  }

  Future<void> _submitBooking() async {
    final nameErr = SecurityGuard.validateName(_nameCtrl.text);
    final contactErr = SecurityGuard.validateContact(_contactCtrl.text);
    if (nameErr != null || contactErr != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(nameErr ?? contactErr!),
          backgroundColor: AppColors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final pkgName = _selectedPackage ??
        (widget.controller.diningPackages.isNotEmpty
            ? widget.controller.diningPackages.first.name
            : 'Custom Private Dining');

    setState(() => _submitting = true);
    try {
      await widget.controller.submitPrivateDiningBooking(
        fullName: _nameCtrl.text,
        contact: _contactCtrl.text,
        preferredDate: _preferredDate,
        guests: _guests,
        packageName: pkgName,
        notes: _notesCtrl.text,
      );

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.cream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: AppColors.border),
          ),
          title: Text('Private Dining Enquiry Saved', style: AppText.display(22)),
          content: Text(
            'Thank you! Your enquiry for $pkgName ($_guests) has been saved securely in our system. Our events team will reach out within 24 hours.',
            style: AppText.body(14),
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.green),
              onPressed: () {
                Navigator.of(ctx).pop();
                _nameCtrl.clear();
                _contactCtrl.clear();
                _notesCtrl.clear();
              },
              child: const Text('Done'),
            ),
          ],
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
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 1020;
    final padX = isCompact ? 18.0 : (width > 1360 ? 64.0 : 32.0);
    final packages = widget.controller.diningPackages;
    final activePkg = _selectedPackage ??
        (packages.isNotEmpty
            ? (packages.where((p) => p.isMostLoved).firstOrNull ?? packages.first).name
            : 'Custom Private Dining');

    return Container(
      width: double.infinity,
      color: AppColors.heroBg,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(
            left: -14,
            top: 8,
            child: BotanicalCornerAccent(size: 165, opacity: 0.22),
          ),
          Column(
            children: [
              if (isCompact)
                Padding(
                  padding: EdgeInsets.fromLTRB(padX, 24, padX, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTopIntro(isCompact: true),
                      const SizedBox(height: 20),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: Image.asset(
                          'assets/pages/private_salon_stage.png',
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 10,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(padX, 28, 16, 16),
                        child: _buildTopIntro(isCompact: false),
                      ),
                    ),
                    Expanded(
                      flex: 11,
                      child: AspectRatio(
                        aspectRatio: 1020 / 564,
                        child: Image.asset(
                          'assets/pages/private_salon_stage.png',
                          fit: BoxFit.cover,
                          alignment: Alignment.topRight,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                    ),
                  ],
                ),

              Padding(
                key: _packagesKey,
                padding: EdgeInsets.fromLTRB(padX, isCompact ? 16 : 8, padX, 48),
                child: isCompact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildPackagesHeader(isCompact: true),
                          const SizedBox(height: 18),
                          _buildPackagesSection(packages, activePkg, isCompact: true),
                          const SizedBox(height: 16),
                          _buildBookingCard(packages, activePkg),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            flex: 8,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildPackagesHeader(isCompact: false),
                                const SizedBox(height: 18),
                                _buildPackagesSection(packages, activePkg, isCompact: false),
                              ],
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 4,
                            child: Transform.translate(
                              offset: const Offset(0, -48),
                              child: _buildBookingCard(packages, activePkg),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPackagesSection(
    List<DiningPackageModel> packages,
    String activePkg, {
    required bool isCompact,
  }) {
    if (widget.controller.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator(color: AppColors.gold)),
      );
    }

    if (packages.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          'No packages found in Supabase `dining_packages` yet. Run supabase/security_firewall_and_schema.sql or add packages in Supabase.',
          style: AppText.body(13.5, color: AppColors.muted),
        ),
      );
    }

    if (isCompact) {
      return Column(
        children: [
          for (final pkg in packages) ...[
            _buildPackageCard(pkg, activePkg == pkg.name),
            const SizedBox(height: 16),
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < packages.length; i++) ...[
          if (i > 0) const SizedBox(width: 14),
          Expanded(child: _buildPackageCard(packages[i], activePkg == packages[i].name)),
        ],
      ],
    );
  }

  Widget _buildTopIntro({required bool isCompact}) {
    final hSize = isCompact ? 38.0 : 58.0;
    final p = widget.controller.profile;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 20, height: 1, color: AppColors.gold),
            const SizedBox(width: 10),
            Text(
              '${p.brandName}  •  ${p.city.toUpperCase()}',
              style: AppText.body(11, color: AppColors.goldDark, weight: FontWeight.w600, letterSpacing: 3.0),
            ),
            const SizedBox(width: 10),
            Container(width: 20, height: 1, color: AppColors.gold),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Private ', style: AppText.display(hSize, color: AppColors.green)),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Text('Dining', style: AppText.displayItalic(hSize + 2, color: AppColors.gold)),
                Positioned(
                  left: 0,
                  right: -20,
                  bottom: -4,
                  child: GoldBrushUnderline(width: isCompact ? 130 : 190),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'for Unforgettable Moments',
          style: AppText.displayItalic(isCompact ? 24 : 34, color: AppColors.green),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            'Intimate gatherings, celebrations and corporate evenings — hosted in our serene private salons with bespoke menus and dedicated service.',
            style: AppText.body(13.5, color: AppColors.body, height: 1.6),
          ),
        ),
        const SizedBox(height: 22),
        Container(
          constraints: const BoxConstraints(maxWidth: 480),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border), bottom: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              Expanded(child: _miniFeature(Icons.groups_outlined, '8 – 40 Guests', 'Intimate & Group Seating')),
              Expanded(child: _miniFeature(Icons.restaurant_menu_outlined, 'Bespoke Menus', 'Curated Live')),
              Expanded(child: _miniFeature(Icons.eco_outlined, 'Dedicated Host', 'Personalised Service')),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 450.ms);
  }

  Widget _miniFeature(IconData icon, String title, String sub) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.gold),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.body(11.5, color: AppColors.green, weight: FontWeight.w600, height: 1.2)),
              Text(sub, style: AppText.body(9.8, color: AppColors.muted, height: 1.25)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPackagesHeader({required bool isCompact}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 18, height: 1, color: AppColors.gold),
            const SizedBox(width: 8),
            Text(
              'OUR PACKAGES',
              style: AppText.body(10.5, color: AppColors.goldDark, weight: FontWeight.w600, letterSpacing: 2.8),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Choose Your ', style: AppText.display(isCompact ? 26 : 32, color: AppColors.green)),
            Text('Experience', style: AppText.displayItalic(isCompact ? 28 : 34, color: AppColors.gold)),
          ],
        ),
      ],
    );
  }

  Widget _buildPackageCard(DiningPackageModel pkg, bool isSelected) {
    final featured = pkg.isMostLoved;

    return TiltCard(
      radius: 18,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: featured ? AppColors.greenDeep : AppColors.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected
                    ? AppColors.gold
                    : (featured ? AppColors.gold.withValues(alpha: 0.45) : AppColors.cardBorder),
                width: isSelected ? 1.6 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: (featured ? AppColors.greenDeep : Colors.black).withValues(alpha: 0.10),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 334 / 142,
                    child: SafeMediaImage(url: pkg.safeImageUrl, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  pkg.description,
                  style: AppText.body(
                    11.5,
                    color: featured ? const Color(0xFFD9E3D7) : AppColors.body,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                for (final f in pkg.features)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      children: [
                        const Icon(Icons.check_rounded, size: 13, color: AppColors.gold),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            f,
                            style: AppText.body(11.2, color: featured ? Colors.white : AppColors.ink, height: 1.25),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
                Center(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'From ',
                          style: AppText.body(11.5, color: featured ? const Color(0xFFCBD5C0) : AppColors.muted),
                        ),
                        TextSpan(
                          text: '₹${pkg.pricePerGuest}',
                          style: AppText.display(
                            17,
                            color: featured ? AppColors.goldLight : AppColors.green,
                            weight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(
                          text: ' per guest',
                          style: AppText.body(11.5, color: featured ? const Color(0xFFCBD5C0) : AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: featured
                      ? FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: AppColors.greenDeep,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                          ),
                          onPressed: () => _selectPackage(pkg),
                          child: const Text('Select Package  →', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                        )
                      : InkWell(
                          onTap: () => _selectPackage(pkg),
                          child: Container(
                            padding: const EdgeInsets.only(bottom: 2),
                            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.gold))),
                            child: Text('Select Package  →', style: AppText.body(12, color: AppColors.green, weight: FontWeight.w600)),
                          ),
                        ),
                ),
              ],
            ),
          ),
          if (featured)
            Positioned(
              top: -11,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.goldLight,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'MOST LOVED',
                    style: AppText.body(
                      9.5,
                      color: AppColors.greenDeep,
                      weight: FontWeight.w800,
                      letterSpacing: 1.6,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(List<DiningPackageModel> packages, String activePkg) {
    final dateText = _preferredDate == null
        ? 'Select date'
        : '${_preferredDate!.day}/${_preferredDate!.month}/${_preferredDate!.year}';

    final packageNames = packages.isNotEmpty
        ? packages.map((p) => p.name).toList()
        : <String>['Custom Private Dining'];

    final dropdownPkg = packageNames.contains(activePkg) ? activePkg : packageNames.first;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.greenDeep.withValues(alpha: 0.14),
            blurRadius: 36,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: Icon(Icons.spa_outlined, size: 22, color: AppColors.gold)),
          const SizedBox(height: 4),
          Text('Reserve Your', style: AppText.display(22, color: AppColors.green), textAlign: TextAlign.center),
          Text('Private Dining', style: AppText.displayItalic(24, color: AppColors.gold), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            'Share your details and our events team will reply within 24 hours.',
            style: AppText.body(11, color: AppColors.muted, height: 1.4),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),

          _fieldLabel('Your Name'),
          TextField(controller: _nameCtrl, decoration: _deco('e.g. Ananya Rao')),
          const SizedBox(height: 10),

          _fieldLabel('Phone / Email'),
          TextField(controller: _contactCtrl, decoration: _deco('e.g. +91 98480 xxxxx')),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Preferred Date'),
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(10),
                      child: InputDecorator(
                        decoration: _deco('').copyWith(
                          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 15, color: AppColors.goldDark),
                        ),
                        child: Text(
                          dateText,
                          style: AppText.body(12, color: _preferredDate == null ? AppColors.muted : AppColors.ink),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Number of Guests'),
                    DropdownButtonFormField<String>(
                      key: ValueKey('guests_$_guests'),
                      initialValue: _guestOptions.contains(_guests) ? _guests : _guestOptions[1],
                      isExpanded: true,
                      decoration: _deco(''),
                      style: AppText.body(12, color: AppColors.ink),
                      items: [
                        for (final g in _guestOptions)
                          DropdownMenuItem(value: g, child: Text(g)),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _guests = v);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          _fieldLabel('Select Package'),
          DropdownButtonFormField<String>(
            key: ValueKey('pkg_${dropdownPkg}_${packageNames.length}'),
            initialValue: dropdownPkg,
            isExpanded: true,
            decoration: _deco(''),
            style: AppText.body(12, color: AppColors.ink),
            items: [
              for (final name in packageNames) DropdownMenuItem(value: name, child: Text(name)),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _selectedPackage = v);
            },
          ),
          const SizedBox(height: 10),

          _fieldLabel('Occasion / Special Requests'),
          TextField(
            controller: _notesCtrl,
            maxLines: 2,
            decoration: _deco('Birthdays, dietary notes, decor...'),
          ),
          const SizedBox(height: 14),

          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
            ),
            onPressed: _submitting ? null : _submitBooking,
            child: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Request Booking  →', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 5,
            children: [
              const Icon(Icons.verified_user_outlined, size: 12, color: AppColors.goldDark),
              Text(
                'Protected by RLS Firewall  •  No advance payment',
                style: AppText.body(10, color: AppColors.muted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(label, style: AppText.body(11, color: AppColors.green, weight: FontWeight.w600)),
      );

  InputDecoration _deco(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: AppText.body(12, color: AppColors.muted),
        isDense: true,
        filled: true,
        fillColor: AppColors.cream,
        contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.gold),
        ),
      );
}
