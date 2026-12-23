import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/security_guard.dart';
import '../models/backend_models.dart';
import '../state/storefront_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_ornaments.dart';

/// 100% Supabase-backed Contact & Guest Suggestions page:
/// Uses the shared Header & Footer from `HomePage`, displays live restaurant
/// contact details from Supabase, and writes validated suggestions to
/// `guest_suggestions` (write-only RLS + WAF).
class ContactPage extends StatefulWidget {
  const ContactPage({super.key, required this.controller});

  final StorefrontController controller;

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _suggestionCtrl = TextEditingController();

  static const List<String> _categories = <String>[
    'Food',
    'Service',
    'Ambience',
    'Menu Idea',
    'Cleanliness',
    'Other',
  ];

  String _selectedCategory = 'Food';
  int _selectedRating = 0;
  double _mapZoom = 1.0;
  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _suggestionCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitSuggestion() async {
    final nameErr = SecurityGuard.validateName(_nameCtrl.text);
    final phoneErr = SecurityGuard.validatePhone(_phoneCtrl.text);
    final emailErr = SecurityGuard.validateEmail(_emailCtrl.text, required: true);
    final suggestionClean = SecurityGuard.sanitize(_suggestionCtrl.text, maxLength: 1000);
    String? suggestionErr;
    if (_selectedRating < 1 || _selectedRating > 5) {
      suggestionErr = 'Please select a star rating (1–5 stars).';
    } else if (suggestionClean.length < 5) {
      suggestionErr = 'Please write your suggestion (at least 5 characters).';
    }

    final firstErr = nameErr ?? phoneErr ?? emailErr ?? suggestionErr;
    if (firstErr != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(firstErr),
          backgroundColor: AppColors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _submitting = true);

    try {
      await widget.controller.submitGuestSuggestion(
        fullName: _nameCtrl.text,
        phone: _phoneCtrl.text,
        email: _emailCtrl.text,
        category: _selectedCategory,
        rating: _selectedRating,
        suggestion: suggestionClean,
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
          title: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.green),
              const SizedBox(width: 10),
              Text('Suggestion Received', style: AppText.display(22)),
            ],
          ),
          content: Text(
            'Thank you for sharing your $_selectedCategory feedback ($_selectedRating/5 ★). Our team will review your suggestion within 24 hours.',
            style: AppText.body(14),
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.green),
              onPressed: () {
                Navigator.of(ctx).pop();
                _nameCtrl.clear();
                _phoneCtrl.clear();
                _emailCtrl.clear();
                _suggestionCtrl.clear();
                setState(() {
                  _selectedCategory = 'Food';
                  _selectedRating = 0;
                });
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
    final isCompact = width < 980;
    final padX = isCompact ? 18.0 : (width > 1360 ? 72.0 : 36.0);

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
          const Positioned(
            right: -14,
            top: 8,
            child: BotanicalCornerAccent(flipX: true, size: 175, opacity: 0.24),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(padX, 28, padX, 42),
            child: Column(
              children: [
                if (isCompact)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLeftSuggestionColumn(isCompact: true),
                      const SizedBox(height: 30),
                      _buildRightInfoAndMap(),
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 11,
                        child: _buildLeftSuggestionColumn(isCompact: false),
                      ),
                      const SizedBox(width: 44),
                      Expanded(
                        flex: 9,
                        child: _buildRightInfoAndMap(),
                      ),
                    ],
                  ),
                const SizedBox(height: 30),
                _buildBottomTrustAndSocials(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftSuggestionColumn({required bool isCompact}) {
    final p = widget.controller.profile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 22, height: 1, color: AppColors.gold),
            const SizedBox(width: 10),
            Text(
              '${p.brandName}  •  CONTACT',
              style: AppText.body(
                11,
                color: AppColors.goldDark,
                weight: FontWeight.w600,
                letterSpacing: 3.0,
              ),
            ),
            const SizedBox(width: 10),
            Container(width: 22, height: 1, color: AppColors.gold),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Share Your ',
              style: AppText.display(
                isCompact ? 38 : 58,
                color: AppColors.green,
                weight: FontWeight.w400,
              ),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Text(
                  'Suggestions',
                  style: AppText.displayItalic(
                    isCompact ? 40 : 62,
                    color: AppColors.gold,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: -18,
                  bottom: -5,
                  child: GoldBrushUnderline(width: isCompact ? 175 : 265),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'We would love to hear from you.\nShare your suggestion and our team will review it within 24 hours.',
          style: AppText.body(14.5, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 22),
        Container(
          padding: EdgeInsets.all(isCompact ? 18 : 24),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.greenDeep.withValues(alpha: 0.08),
                blurRadius: 34,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isCompact) ...[
                _boxedField('Full Name *', Icons.person_outline_rounded, 'Your name', _nameCtrl),
                const SizedBox(height: 12),
                _boxedField('Phone Number *', Icons.phone_outlined, '+91 •• ••• •••••', _phoneCtrl, keyboardType: TextInputType.phone),
              ] else
                Row(
                  children: [
                    Expanded(
                      child: _boxedField('Full Name *', Icons.person_outline_rounded, 'Your name', _nameCtrl),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _boxedField('Phone Number *', Icons.phone_outlined, '+91 •• ••• •••••', _phoneCtrl, keyboardType: TextInputType.phone),
                    ),
                  ],
                ),
              const SizedBox(height: 12),
              _boxedField(
                'Email Address *',
                Icons.mail_outline_rounded,
                'you@example.com',
                _emailCtrl,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              if (isCompact) ...[
                _categoryDropdown(),
                const SizedBox(height: 12),
                _ratingSelector(),
              ] else
                Row(
                  children: [
                    Expanded(child: _categoryDropdown()),
                    const SizedBox(width: 14),
                    Expanded(child: _ratingSelector()),
                  ],
                ),
              const SizedBox(height: 12),
              _fieldContainer(
                label: 'Your Suggestion *',
                child: TextField(
                  controller: _suggestionCtrl,
                  maxLines: 4,
                  minLines: 4,
                  style: AppText.body(13.5, color: AppColors.ink),
                  decoration: InputDecoration(
                    hintText: 'Write your suggestion here',
                    hintStyle: AppText.body(13, color: AppColors.muted),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 18,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.fromLTRB(26, 14, 14, 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45)),
                      ),
                    ),
                    onPressed: _submitting ? null : _submitSuggestion,
                    child: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Submit Suggestion',
                                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.goldLight.withValues(alpha: 0.7)),
                                ),
                                child: const Icon(Icons.arrow_forward_rounded, size: 12, color: AppColors.goldLight),
                              ),
                            ],
                          ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified_user_outlined, size: 17, color: AppColors.goldDark),
                      const SizedBox(width: 7),
                      Text(
                        'Thank you for helping us improve.',
                        style: AppText.body(12, color: AppColors.body),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 450.ms);
  }

  Widget _boxedField(
    String label,
    IconData icon,
    String hint,
    TextEditingController ctrl, {
    TextInputType? keyboardType,
  }) {
    return _fieldContainer(
      label: label,
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.goldDark),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: ctrl,
              keyboardType: keyboardType,
              style: AppText.body(13, color: AppColors.ink),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppText.body(12.5, color: AppColors.muted),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryDropdown() {
    return _fieldContainer(
      label: 'Category *',
      child: Row(
        children: [
          const Icon(Icons.calendar_today_outlined, size: 15, color: AppColors.goldDark),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedCategory,
                isExpanded: true,
                isDense: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.muted),
                style: AppText.body(13, color: AppColors.ink),
                items: _categories
                    .map((cat) => DropdownMenuItem<String>(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedCategory = v);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ratingSelector() {
    return _fieldContainer(
      label: 'Rating *',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (index) {
          final starValue = index + 1;
          final active = starValue <= _selectedRating;
          return Semantics(
            label: '$starValue star',
            button: true,
            child: InkWell(
              onTap: () => setState(() => _selectedRating = starValue),
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding: const EdgeInsets.only(right: 6, top: 1, bottom: 1),
                child: Icon(
                  active ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 22,
                  color: active ? AppColors.gold : AppColors.goldDark.withValues(alpha: 0.72),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _fieldContainer({required String label, required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.body(10.5, color: AppColors.green, weight: FontWeight.w600)),
          const SizedBox(height: 5),
          child,
        ],
      ),
    );
  }

  Widget _buildRightInfoAndMap() {
    final p = widget.controller.profile;
    final phones = [
      if (p.phonePrimary.isNotEmpty) p.phonePrimary,
      if (p.phoneSecondary.isNotEmpty) p.phoneSecondary,
    ].join('\n');
    final emails = [
      if (p.emailReservations.isNotEmpty) p.emailReservations,
      if (p.emailGeneral.isNotEmpty) p.emailGeneral,
    ].join('\n');
    final hours = [
      if (p.openHours.isNotEmpty) p.openHours,
      if (p.lastOrderNote.isNotEmpty) p.lastOrderNote,
    ].join('\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _contactRow(
          Icons.location_on_outlined,
          'Visit Us',
          p.address.isNotEmpty ? p.address : p.city,
          actionText: 'Get Directions  →',
        ),
        if (phones.isNotEmpty) ...[
          const SizedBox(height: 18),
          _contactRow(Icons.call_outlined, 'Call Us', phones),
        ],
        if (emails.isNotEmpty) ...[
          const SizedBox(height: 18),
          _contactRow(Icons.mail_outline_rounded, 'Email Us', emails),
        ],
        if (hours.isNotEmpty) ...[
          const SizedBox(height: 18),
          _contactRow(Icons.access_time_rounded, 'Opening Hours', hours),
        ],
        const SizedBox(height: 24),
        _buildInteractiveMapCard(p),
      ],
    ).animate().fadeIn(delay: 120.ms, duration: 480.ms);
  }

  Widget _contactRow(IconData icon, String title, String details, {String? actionText}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.greenDeep,
            border: Border.all(color: AppColors.gold, width: 1.2),
          ),
          child: Icon(icon, size: 20, color: AppColors.goldLight),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.display(18, color: AppColors.green)),
              const SizedBox(height: 3),
              Text(details, style: AppText.body(13, color: AppColors.body, height: 1.5)),
              if (actionText != null) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.only(bottom: 2),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.gold))),
                  child: Text(actionText, style: AppText.body(12.5, color: AppColors.green, weight: FontWeight.w600)),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInteractiveMapCard(RestaurantProfile profile) {
    final cityLabel = profile.city.isNotEmpty ? profile.city : 'Vijayawada';
    final addressLabel = profile.address.isNotEmpty ? profile.address : cityLabel;

    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.greenDeep.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedScale(
                duration: const Duration(milliseconds: 220),
                scale: _mapZoom,
                child: CustomPaint(painter: _VijayawadaMapPainter()),
              ),
            ),
            Positioned(
              right: 26,
              bottom: 36,
              child: Text(
                cityLabel,
                style: AppText.body(10.5, color: AppColors.greenDeep, weight: FontWeight.w600),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.greenDeep,
                      border: Border.all(color: AppColors.goldLight, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.greenDeep.withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.spa_outlined, size: 22, color: AppColors.goldLight),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      profile.brandName,
                      style: AppText.display(14, color: AppColors.green, weight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 12,
              top: 12,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () => setState(() => _mapZoom = (_mapZoom + 0.15).clamp(1.0, 1.6)),
                      child: const Padding(
                        padding: EdgeInsets.all(7),
                        child: Icon(Icons.add_rounded, size: 17, color: AppColors.green),
                      ),
                    ),
                    Container(width: 24, height: 1, color: AppColors.border),
                    InkWell(
                      onTap: () => setState(() => _mapZoom = (_mapZoom - 0.15).clamp(1.0, 1.6)),
                      child: const Padding(
                        padding: EdgeInsets.all(7),
                        child: Icon(Icons.remove_rounded, size: 17, color: AppColors.green),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 14,
              bottom: 14,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.greenDeep,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Location: $addressLabel'),
                      backgroundColor: AppColors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.near_me_rounded, size: 14, color: AppColors.goldLight),
                label: const Text('Open in Google Maps', style: TextStyle(fontSize: 12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomTrustAndSocials() {
    final p = widget.controller.profile;
    final trust = Wrap(
      spacing: 24,
      runSpacing: 14,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GoldClocheIcon(size: 26),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Fine Dining', style: AppText.body(12.5, color: AppColors.green, weight: FontWeight.w600, height: 1.2)),
                Text('Authentic & Contemporary', style: AppText.body(10.5, color: AppColors.muted, height: 1.2)),
              ],
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.eco_outlined, size: 22, color: AppColors.gold),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Fresh Ingredients', style: AppText.body(12.5, color: AppColors.green, weight: FontWeight.w600, height: 1.2)),
                Text('Sourced Daily', style: AppText.body(10.5, color: AppColors.muted, height: 1.2)),
              ],
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${p.guestRating.toStringAsFixed(1)} Rated by Our Guests', style: AppText.body(12.5, color: AppColors.green, weight: FontWeight.w600, height: 1.2)),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(5, (_) => const Icon(Icons.star_rounded, size: 12, color: AppColors.gold)),
            ),
          ],
        ),
      ],
    );

    final socials = Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Follow Us', style: AppText.display(16, color: AppColors.green)),
        Container(width: 24, height: 1, color: AppColors.gold),
        _socialCircle(Icons.camera_alt_outlined),
        _socialCircle(Icons.facebook_rounded),
        _socialCircle(Icons.music_note_rounded),
        _socialCircle(Icons.chat_bubble_outline_rounded),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(p.brandName, style: AppText.display(13, color: AppColors.green)),
            Text('— EST. ${p.establishedYear} —', style: AppText.body(9, color: AppColors.goldDark, letterSpacing: 1.6)),
          ],
        ),
        const Icon(Icons.spa_outlined, size: 22, color: AppColors.gold),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 18),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 16,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [trust, socials],
      ),
    );
  }

  Widget _socialCircle(IconData icon) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.cardBg,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.65)),
      ),
      child: Icon(icon, size: 16, color: AppColors.green),
    );
  }
}

class _VijayawadaMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFF0E9DC));
    final park = Path()
      ..moveTo(0, size.height * 0.52)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.65, size.width * 0.65, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(park, Paint()..color = const Color(0xFFD5E1C8));

    final river = Path()
      ..moveTo(0, size.height * 0.66)
      ..quadraticBezierTo(size.width * 0.32, size.height * 0.72, size.width * 0.56, size.height);
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFFB5D3D6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14,
    );

    final blockPaint = Paint()..color = const Color(0xFFE7DEC9);
    for (var i = 0; i < 6; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(size.width * (0.06 + i * 0.16), size.height * 0.10, 48, 34), const Radius.circular(4)),
        blockPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(size.width * (0.12 + i * 0.15), size.height * 0.32, 52, 32), const Radius.circular(4)),
        blockPaint,
      );
    }

    final roadBorder = Paint()
      ..color = const Color(0xFFD8CEB8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;
    final roadFill = Paint()
      ..color = const Color(0xFFFAF6EE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;

    for (final p in [
      Path()..moveTo(0, size.height * 0.22)..lineTo(size.width, size.height * 0.84),
      Path()..moveTo(size.width * 0.82, 0)..lineTo(size.width * 0.68, size.height),
      Path()..moveTo(size.width * 0.28, 0)..lineTo(size.width * 0.08, size.height),
    ]) {
      canvas.drawPath(p, roadBorder);
      canvas.drawPath(p, roadFill);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
