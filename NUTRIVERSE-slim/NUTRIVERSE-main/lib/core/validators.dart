import 'package:nutriverse/core/l10n.dart' show tr;

/// Central place for every form-validation rule in the app.
/// Each validator returns `null` when the value is valid, otherwise a short
/// message that tells the user exactly how to fix it.
class Validators {
  Validators._();

  // ---------------------------------------------------------------- email
  static const _localChars = r"[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+";
  static final RegExp _email = RegExp(
    '^$_localChars(?:\\.$_localChars)*'
    '@(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\\.)+[A-Za-z]{2,}\$',
  );

  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return tr('Enter your email address');
    if (v.length > 254) return tr('Email is too long');
    if (v.contains(' ') || !_email.hasMatch(v)) {
      return tr('Enter a valid email, like name@example.com');
    }
    return null;
  }

  // ------------------------------------------------------------ full name
  static final RegExp _name = RegExp(r"^[\p{L}][\p{L}\p{M} '.-]*$", unicode: true);

  static String? fullName(String? value) {
    final v = (value ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
    if (v.isEmpty) return tr('Enter your full name');
    if (v.length < 2) return tr('Name must be at least 2 characters');
    if (v.length > 50) return tr('Name must be 50 characters or fewer');
    if (!_name.hasMatch(v)) {
      return tr('Use letters only (no numbers or symbols)');
    }
    return null;
  }

  // ---------------------------------------------------------------- phone
  /// Converts Arabic-Indic / Persian digits to 0-9 and drops spaces, dashes
  /// and brackets so `٠١٠ 1234-5678` and `010 1234 5678` are treated the same.
  static String _cleanPhone(String input) {
    final buffer = StringBuffer();
    for (final unit in input.runes) {
      if (unit >= 0x0660 && unit <= 0x0669) {
        buffer.writeCharCode(0x30 + unit - 0x0660);
      } else if (unit >= 0x06F0 && unit <= 0x06F9) {
        buffer.writeCharCode(0x30 + unit - 0x06F0);
      } else {
        buffer.writeCharCode(unit);
      }
    }
    return buffer.toString().replaceAll(RegExp(r'[\s\-()]'), '');
  }

  // Mobile: exactly 11 digits starting with 01.
  static final RegExp _phone = RegExp(r'^01\d{9}$');

  static String? phone(String? value) {
    final v = _cleanPhone(value ?? '');
    if (v.isEmpty) return tr('Enter your mobile number');
    if (!_phone.hasMatch(v)) return tr('Enter 11 digits starting with 01');
    return null;
  }

  /// Returns the cleaned number, or `null` when it is not valid.
  static String? normalizePhone(String value) {
    final v = _cleanPhone(value);
    return _phone.hasMatch(v) ? v : null;
  }

  // ------------------------------------------------------------- password
  static const int passwordMin = 8;
  static const int passwordMax = 64;

  /// Live checklist shown under the register password field.
  static List<({String label, bool met})> passwordRules(String p) => [
        (label: 'At least $passwordMin characters', met: p.length >= passwordMin),
        (label: 'One uppercase letter (A-Z)', met: RegExp(r'[A-Z]').hasMatch(p)),
        (label: 'One lowercase letter (a-z)', met: RegExp(r'[a-z]').hasMatch(p)),
        (label: 'One number (0-9)', met: RegExp(r'\d').hasMatch(p)),
      ];

  /// Strong-password rules, used when creating an account.
  static String? newPassword(String? value) {
    final p = value ?? '';
    if (p.isEmpty) return tr('Create a password');
    if (p.contains(RegExp(r'\s'))) return tr('Password cannot contain spaces');
    if (p.length > passwordMax) {
      return 'Password must be $passwordMax characters or fewer';
    }
    if (p.length < passwordMin) {
      return 'Password must be at least $passwordMin characters';
    }
    if (!RegExp(r'[A-Z]').hasMatch(p)) return tr('Add at least one uppercase letter');
    if (!RegExp(r'[a-z]').hasMatch(p)) return tr('Add at least one lowercase letter');
    if (!RegExp(r'\d').hasMatch(p)) return tr('Add at least one number');
    return null;
  }

  /// Login only checks that something was typed. Showing complexity rules
  /// here would tell an attacker what a valid password looks like.
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return tr('Enter your password');
    return null;
  }

  static String? Function(String?) confirmPassword(String Function() original) {
    return (value) {
      if (value == null || value.isEmpty) return tr('Confirm your password');
      if (value != original()) return tr('Passwords do not match');
      return null;
    };
  }
}
