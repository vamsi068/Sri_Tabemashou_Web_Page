import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_ornaments.dart';

/// Pin-to-pin Contact & Reserve Your Table page matching the uploaded Contact mockup:
/// Full interactive reservation form (Name, Phone, Email, Date, Time, Guests, Occasion, Requests),
/// 4 emerald-badge contact info rows, interactive zoomable Vijayawada location map card,
/// and Follow Us + stats footer strip.
class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _requestsCtrl = TextEditingController();

  DateTime? _selectedDate;
  String _selectedTime = '7:30 PM';
  String _selectedGuests = '2 Guests';
  String _selectedOccasion = 'Birthday';
  double _mapZoom = 1.0;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _requestsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _confirmReservation() {
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your Full Name and Phone Number.'),
          backgroundColor: AppColors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final dateLabel = _selectedDate == null
        ? 'Today'
        : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}';

    showDialog<void>(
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
            Text('Table Request Confirmed', style: AppText.display(22)),
          ],
        ),
        content: Text(
          'Thank you, $name! Your table for $_selectedGuests on $dateLabel at $_selectedTime has been requested. Our Vijayawada host team will confirm at $phone within 30 minutes.',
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
              _requestsCtrl.clear();
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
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
                      _buildLeftReservationColumn(isCompact: true),
                      const SizedBox(height: 30),
                      _buildRightInfoAndMap(isCompact: true),
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 11,
                        child: _buildLeftReservationColumn(isCompact: false),
                      ),
                      const SizedBox(width: 44),
                      Expanded(
                        flex: 9,
                        child: _buildRightInfoAndMap(isCompact: false),
                      ),
                    ],
                  ),
                const SizedBox(height: 30),
                _buildBottomTrustAndSocials(isCompact),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftReservationColumn({required bool isCompact}) {
    final dateStr = _selectedDate == null
        ? 'Select date'
        : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 22, height: 1, color: AppColors.gold),
            const SizedBox(width: 10),
            Text(
              'SRI TABEMASHOU  •  CONTACT',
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
              'Reserve Your ',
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
                  'Table',
                  style: AppText.displayItalic(
                    isCompact ? 40 : 62,
                    color: AppColors.gold,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: -20,
                  bottom: -5,
                  child: GoldBrushUnderline(width: isCompact ? 120 : 185),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'We would be delighted to host you.\nShare your details and our team will confirm your reservation within 30 minutes during opening hours.',
          style: AppText.body(14, color: AppColors.body, height: 1.6),
        ),
        const SizedBox(height: 22),

        // Elevated Reservation Form Card matching Contact mockup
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
              // Row 1: Full Name + Phone Number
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

              // Row 2: Email Address
              _boxedField('Email Address *', Icons.mail_outline_rounded, 'you@example.com', _emailCtrl, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),

              // Row 3: Date | Time | Guests
              if (isCompact) ...[
                _datePickerField(dateStr),
                const SizedBox(height: 12),
                _timeDropdown(),
                const SizedBox(height: 12),
                _guestsDropdown(),
              ] else
                Row(
                  children: [
                    Expanded(child: _datePickerField(dateStr)),
                    const SizedBox(width: 12),
                    Expanded(child: _timeDropdown()),
                    const SizedBox(width: 12),
                    Expanded(child: _guestsDropdown()),
                  ],
                ),
              const SizedBox(height: 12),

              // Row 4: Occasion
              _fieldContainer(
                label: 'Occasion (Optional)',
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedOccasion,
                    isExpanded: true,
                    isDense: true,
                    style: AppText.body(13, color: AppColors.ink),
                    items: const [
                      DropdownMenuItem(value: 'Birthday', child: Text('Birthday')),
                      DropdownMenuItem(value: 'Anniversary', child: Text('Anniversary')),
                      DropdownMenuItem(value: 'Business Dinner', child: Text('Business Dinner')),
                      DropdownMenuItem(value: 'Family Gathering', child: Text('Family Gathering')),
                      DropdownMenuItem(value: 'None', child: Text('None')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedOccasion = v);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Row 5: Special Requests
              _fieldContainer(
                label: 'Special Requests (Optional)',
                child: TextField(
                  controller: _requestsCtrl,
                  maxLines: 2,
                  style: AppText.body(13, color: AppColors.ink),
                  decoration: InputDecoration(
                    hintText: 'Seating preference, dietary requirements, allergies...',
                    hintStyle: AppText.body(12.5, color: AppColors.muted),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Confirm CTA + Instant confirmation badge
              Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.fromLTRB(24, 14, 14, 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45)),
                      ),
                    ),
                    onPressed: _confirmReservation,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Confirm Reservation', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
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
                      const Icon(Icons.verified_user_outlined, size: 16, color: AppColors.goldDark),
                      const SizedBox(width: 6),
                      Text(
                        'Instant confirmation  •  No advance payment required',
                        style: AppText.body(11.5, color: AppColors.body),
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

  Widget _datePickerField(String dateStr) {
    return InkWell(
      onTap: _pickDate,
      borderRadius: BorderRadius.circular(12),
      child: _fieldContainer(
        label: 'Date *',
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined, size: 15, color: AppColors.goldDark),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                dateStr,
                style: AppText.body(12.5, color: _selectedDate == null ? AppColors.muted : AppColors.ink),
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.muted),
          ],
        ),
      ),
    );
  }

  Widget _timeDropdown() {
    return _fieldContainer(
      label: 'Time *',
      child: Row(
        children: [
          const Icon(Icons.access_time_rounded, size: 15, color: AppColors.goldDark),
          const SizedBox(width: 7),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedTime,
                isExpanded: true,
                isDense: true,
                style: AppText.body(12.5, color: AppColors.ink),
                items: const [
                  DropdownMenuItem(value: '12:30 PM', child: Text('12:30 PM')),
                  DropdownMenuItem(value: '1:30 PM', child: Text('1:30 PM')),
                  DropdownMenuItem(value: '7:00 PM', child: Text('7:00 PM')),
                  DropdownMenuItem(value: '7:30 PM', child: Text('7:30 PM')),
                  DropdownMenuItem(value: '8:30 PM', child: Text('8:30 PM')),
                  DropdownMenuItem(value: '9:30 PM', child: Text('9:30 PM')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _selectedTime = v);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _guestsDropdown() {
    return _fieldContainer(
      label: 'Guests *',
      child: Row(
        children: [
          const Icon(Icons.groups_outlined, size: 16, color: AppColors.goldDark),
          const SizedBox(width: 7),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedGuests,
                isExpanded: true,
                isDense: true,
                style: AppText.body(12.5, color: AppColors.ink),
                items: const [
                  DropdownMenuItem(value: '2 Guests', child: Text('2 Guests')),
                  DropdownMenuItem(value: '4 Guests', child: Text('4 Guests')),
                  DropdownMenuItem(value: '6 Guests', child: Text('6 Guests')),
                  DropdownMenuItem(value: '8+ Guests', child: Text('8+ Guests')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _selectedGuests = v);
                },
              ),
            ),
          ),
        ],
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

  Widget _buildRightInfoAndMap({required bool isCompact}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _contactRow(
          Icons.location_on_outlined,
          'Visit Us',
          'MG Road, Benz Circle, Vijayawada, AP 520010',
          actionText: 'Get Directions  →',
        ),
        const SizedBox(height: 18),
        _contactRow(
          Icons.call_outlined,
          'Call Us',
          '+91 866 245 6789\n+91 98480 12345',
        ),
        const SizedBox(height: 18),
        _contactRow(
          Icons.mail_outline_rounded,
          'Email Us',
          'reserve@sritabemashou.com\nhello@sritabemashou.com',
        ),
        const SizedBox(height: 18),
        _contactRow(
          Icons.access_time_rounded,
          'Opening Hours',
          'Open Daily  •  11 AM – 11 PM\nKitchen last order 10:30 PM',
        ),
        const SizedBox(height: 24),

        // Interactive Stylized Vijayawada Location Map Card matching Contact mockup
        _buildInteractiveMapCard(),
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
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.gold)),
                  ),
                  child: Text(
                    actionText,
                    style: AppText.body(12.5, color: AppColors.green, weight: FontWeight.w600),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInteractiveMapCard() {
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
            // Zoomable illustrated map canvas
            Positioned.fill(
              child: AnimatedScale(
                duration: const Duration(milliseconds: 220),
                scale: _mapZoom,
                child: CustomPaint(painter: _VijayawadaMapPainter()),
              ),
            ),

            // Road labels
            Positioned(
              left: 22,
              top: 48,
              child: Transform.rotate(
                angle: 0.42,
                child: Text(
                  'MG Road (Bandar Rd)',
                  style: AppText.body(10.5, color: AppColors.greenDeep, weight: FontWeight.w600),
                ),
              ),
            ),
            Positioned(
              right: 26,
              bottom: 36,
              child: Text(
                'Benz Circle  •  Vijayawada',
                style: AppText.body(10.5, color: AppColors.greenDeep, weight: FontWeight.w600),
              ),
            ),

            // Center Sri Tabemashou Emerald Lotus Pin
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
                      'Sri Tabemashou',
                      style: AppText.display(15, color: AppColors.green, weight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

            // + / - interactive zoom controls (top-right)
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

            // Bottom-left "Open in Google Maps" pill button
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
                    const SnackBar(
                      content: Text('Location: Sri Tabemashou, MG Road, Vijayawada, Andhra Pradesh'),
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

  Widget _buildBottomTrustAndSocials(bool isCompact) {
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
            Text('4.9 Rated by Our Guests', style: AppText.body(12.5, color: AppColors.green, weight: FontWeight.w600, height: 1.2)),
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
            Text('SRI TABEMASHOU', style: AppText.display(13, color: AppColors.green)),
            Text('— EST. 2018 —', style: AppText.body(9, color: AppColors.goldDark, letterSpacing: 1.6)),
          ],
        ),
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
    // Warm parchment map ground
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF0E9DC),
    );

    // Subtle botanical green park zone (bottom-left)
    final park = Path()
      ..moveTo(0, size.height * 0.52)
      ..quadraticBezierTo(size.width * 0.35, size.height * 0.65, size.width * 0.65, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(park, Paint()..color = const Color(0xFFD5E1C8));

    // Subtle Krishna canal water ribbon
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

    // City street blocks
    final blockPaint = Paint()..color = const Color(0xFFE7DEC9);
    for (var i = 0; i < 6; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * (0.06 + i * 0.16), size.height * 0.10, 48, 34),
          const Radius.circular(4),
        ),
        blockPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width * (0.12 + i * 0.15), size.height * 0.32, 52, 32),
          const Radius.circular(4),
        ),
        blockPaint,
      );
    }

    // Major diagonal avenues
    final roadBorder = Paint()
      ..color = const Color(0xFFD8CEB8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;
    final roadFill = Paint()
      ..color = const Color(0xFFFAF6EE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;

    final ave1 = Path()
      ..moveTo(0, size.height * 0.22)
      ..lineTo(size.width, size.height * 0.84);
    final ave2 = Path()
      ..moveTo(size.width * 0.82, 0)
      ..lineTo(size.width * 0.68, size.height);
    final ave3 = Path()
      ..moveTo(size.width * 0.28, 0)
      ..lineTo(size.width * 0.08, size.height);

    for (final p in [ave1, ave2, ave3]) {
      canvas.drawPath(p, roadBorder);
      canvas.drawPath(p, roadFill);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
