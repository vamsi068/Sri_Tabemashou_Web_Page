/// Client-side Application Security Firewall (WAF) helpers:
/// - Strict input sanitization against XSS / script / control-char injection
/// - Form validation rules matching PostgreSQL CHECK constraints
/// - Trusted HTTPS media URL allow-list
/// - Per-action rate limiter to block rapid form-submission floods
abstract final class SecurityGuard {
  static final RegExp _controlChars = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]');
  static final RegExp _htmlTags = RegExp(r'<[^>]*>');
  static final RegExp _dangerousSchemes = RegExp(
    r'(javascript:|data:text/html|vbscript:|on[a-z]+\s*=)',
    caseSensitive: false,
  );
  static final RegExp _phoneRegex = RegExp(r'^[0-9+\-\s()]{7,20}$');
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  /// Strict host allow-list for remote media rendered in the browser.
  static const Set<String> _trustedMediaHosts = <String>{
    'zevojyhbujsyieftyamz.supabase.co',
    'images.higgs.ai',
    'd8j0ntlcm91z4.cloudfront.net',
    'images.unsplash.com',
  };

  /// Strips unsafe HTML/script/control characters and enforces max length.
  static String sanitize(String input, {int maxLength = 300}) {
    var out = input
        .replaceAll(_controlChars, '')
        .replaceAll(_htmlTags, '')
        .replaceAll(_dangerousSchemes, '')
        .trim();
    if (out.length > maxLength) {
      out = out.substring(0, maxLength);
    }
    return out;
  }

  static String? validateName(String raw) {
    final v = sanitize(raw, maxLength: 80);
    if (v.length < 2) return 'Please enter your full name (at least 2 characters).';
    return null;
  }

  static String? validatePhone(String raw) {
    final v = sanitize(raw, maxLength: 20);
    if (!_phoneRegex.hasMatch(v)) {
      return 'Please enter a valid phone number (7–20 digits).';
    }
    return null;
  }

  static String? validateEmail(String raw, {bool required = false}) {
    final v = sanitize(raw, maxLength: 120);
    if (v.isEmpty) {
      return required ? 'Please enter your email address.' : null;
    }
    if (!_emailRegex.hasMatch(v)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? validateContact(String raw) {
    final v = sanitize(raw, maxLength: 100);
    if (v.length < 6) {
      return 'Please enter a valid phone number or email address.';
    }
    return null;
  }

  /// Ensures only local bundled assets/videos or HTTPS URLs from allow-listed hosts load.
  static bool isTrustedMediaUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;
    if ((trimmed.startsWith('assets/') || trimmed.startsWith('videos/')) &&
        !trimmed.contains('..')) {
      return true;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme != 'https') return false;
    return _trustedMediaHosts.contains(uri.host.toLowerCase());
  }
}

/// Simple client-side rate limiter to throttle accidental double-clicks or spam bots
/// (paired with authoritative server-side PostgreSQL rate-limiting triggers).
class ActionRateLimiter {
  ActionRateLimiter({this.cooldown = const Duration(seconds: 8)});

  final Duration cooldown;
  final Map<String, DateTime> _lastAction = <String, DateTime>{};

  /// Returns null if allowed, or a user-friendly wait message if throttled.
  String? checkAndRecord(String actionKey) {
    final now = DateTime.now();
    final prev = _lastAction[actionKey];
    if (prev != null) {
      final elapsed = now.difference(prev);
      if (elapsed < cooldown) {
        final remaining = (cooldown - elapsed).inSeconds.clamp(1, 60);
        return 'Please wait ${remaining}s before submitting again.';
      }
    }
    _lastAction[actionKey] = now;
    return null;
  }
}
