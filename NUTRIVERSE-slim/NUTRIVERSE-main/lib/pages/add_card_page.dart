import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/core/theme/app_colors.dart';
import 'package:nutriverse/core/theme_toggle.dart';

/// What the order keeps about a card: only the brand and the last 4 digits.
/// The full number and the CVV are never stored or sent anywhere.
class SavedCard {
  const SavedCard({
    required this.brand,
    required this.last4,
    required this.expiry,
  });
  final String brand; // 'Visa' | 'Mastercard' | 'Amex'
  final String last4;
  final String expiry; // MM/YY
}

String detectBrand(String digits) {
  if (digits.startsWith('4')) return 'Visa';
  if (digits.startsWith('34') || digits.startsWith('37')) return 'Amex';
  final two = digits.length >= 2 ? int.tryParse(digits.substring(0, 2)) : null;
  final four = digits.length >= 4 ? int.tryParse(digits.substring(0, 4)) : null;
  if ((two != null && two >= 51 && two <= 55) ||
      (four != null && four >= 2221 && four <= 2720)) {
    return 'Mastercard';
  }
  return '';
}

bool luhnValid(String digits) {
  var sum = 0;
  var alt = false;
  for (var i = digits.length - 1; i >= 0; i--) {
    var n = int.parse(digits[i]);
    if (alt) {
      n *= 2;
      if (n > 9) n -= 9;
    }
    sum += n;
    alt = !alt;
  }
  return digits.isNotEmpty && sum % 10 == 0;
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue next) {
    final digits = next.text.replaceAll(RegExp(r'\D'), '');
    final amex = detectBrand(digits) == 'Amex';
    final max = amex ? 15 : 16;
    final d = digits.length > max ? digits.substring(0, max) : digits;
    final cuts = amex ? [4, 10] : [4, 8, 12];
    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (cuts.contains(i)) b.write(' ');
      b.write(d[i]);
    }
    final t = b.toString();
    return TextEditingValue(
      text: t,
      selection: TextSelection.collapsed(offset: t.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue next) {
    var d = next.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 4) d = d.substring(0, 4);
    // 2..9 can only be a month on its own: "5" -> "05"
    if (d.length == 1 && int.parse(d) > 1 && next.text.length > old.text.length) {
      d = '0$d';
    }
    final t = d.length > 2 ? '${d.substring(0, 2)}/${d.substring(2)}' : d;
    return TextEditingValue(
      text: t,
      selection: TextSelection.collapsed(offset: t.length),
    );
  }
}

/// "Add new card" page.
/// This only CHECKS the card details (number, date, CVV). No payment
/// provider is connected, so nothing is charged: the customer pays the card
/// when the order arrives, exactly as the order screen says.
class AddCardPage extends StatefulWidget {
  const AddCardPage({super.key});

  @override
  State<AddCardPage> createState() => _AddCardPageState();
}

class _AddCardPageState extends State<AddCardPage> {
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  final _numberFocus = FocusNode();

  /// Becomes true after the first tap on "Add card", so that every field
  /// that is still wrong or empty shows its own message.
  bool _tried = false;

  String get _digits => _number.text.replaceAll(RegExp(r'\D'), '');
  String get _brand => detectBrand(_digits);

  bool get _numberOk {
    final d = _digits;
    final len = _brand == 'Amex' ? 15 : 16;
    // No payment provider is connected, so only the length is checked.
    // (A real checksum test rejects made-up numbers.)
    return d.length == len;
  }

  bool get _expiryOk {
    final m = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(_expiry.text);
    if (m == null) return false;
    final month = int.parse(m.group(1)!);
    final year = 2000 + int.parse(m.group(2)!);
    if (month < 1 || month > 12) return false;
    final now = DateTime.now();
    // valid through the END of the printed month
    return DateTime(year, month + 1).isAfter(now) && year <= now.year + 20;
  }

  bool get _cvvOk => _cvv.text.length == (_brand == 'Amex' ? 4 : 3);

  bool get _ready => _numberOk && _expiryOk && _cvvOk;

  String? _numberError() {
    final len = _brand == 'Amex' ? 15 : 16;
    if (_digits.isEmpty) {
      return _tried ? tr('Enter the card number') : null;
    }
    if (_digits.length < len) {
      return _tried
          ? tr('The card number is incomplete ($len digits needed)')
          : null;
    }
    return null;
  }

  String? _expiryError() {
    if (_expiry.text.length < 5) {
      return _tried ? tr('Enter the expiry date as MM/YY') : null;
    }
    if (_expiryOk) return null;
    final m = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(_expiry.text);
    final month = m == null ? 0 : int.parse(m.group(1)!);
    if (month < 1 || month > 12) return tr('Month must be 01 to 12');
    return tr('This card has expired');
  }

  String? _cvvError() {
    if (!_tried || _cvvOk) return null;
    return tr('Enter the CVV (${_brand == 'Amex' ? 4 : 3} digits)');
  }

  @override
  void initState() {
    super.initState();
    for (final c in [_number, _expiry, _cvv]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _number.dispose();
    _expiry.dispose();
    _cvv.dispose();
    _numberFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_ready) {
      // Do not stay silent: show what is missing and jump to the first
      // field that needs attention.
      setState(() => _tried = true);
      if (!_numberOk) _numberFocus.requestFocus();
      return;
    }
    final d = _digits;
    Navigator.pop(
      context,
      SavedCard(
        brand: _brand.isEmpty ? 'Card' : _brand,
        last4: d.substring(d.length - 4),
        expiry: _expiry.text,
      ),
    );
  }

  InputDecoration _decoration(
    BuildContext context, {
    required String hint,
    Widget? suffix,
    String? error,
  }) {
    final cs = Theme.of(context).colorScheme;
    OutlineInputBorder border(Color c, [double w = 1.2]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      hintText: hint,
      errorText: error,
      suffixIcon: suffix == null
          ? null
          : Padding(
              padding: const EdgeInsetsDirectional.only(end: 14),
              child: suffix,
            ),
      suffixIconConstraints: const BoxConstraints(minHeight: 0, minWidth: 0),
      contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      filled: false,
      enabledBorder: border(cs.outlineVariant),
      focusedBorder: border(Citrus.forest, 1.8),
      errorBorder: border(Citrus.tangerine),
      focusedErrorBorder: border(Citrus.tangerine, 1.8),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const bigText = TextStyle(fontSize: 19, fontWeight: FontWeight.w600);

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 72,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16),
          child: Center(
            child: Material(
              shape: CircleBorder(side: BorderSide(color: cs.outlineVariant)),
              color: Colors.transparent,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.pop(context),
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'Add new card',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        actions: const [ThemeToggleButton()],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Enter card details',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: _number,
                          focusNode: _numberFocus,
                          autofocus: true,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.creditCardNumber],
                          inputFormatters: [_CardNumberFormatter()],
                          style: bigText,
                          decoration: _decoration(
                            context,
                            hint: tr('Card number'),
                            error: _numberError(),
                            suffix: _BrandLogos(active: _brand),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _expiry,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [
                                  AutofillHints.creditCardExpirationDate,
                                ],
                                inputFormatters: [_ExpiryFormatter()],
                                style: bigText,
                                decoration: _decoration(
                                  context,
                                  hint: 'MM/YY',
                                  error: _expiryError(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: TextField(
                                controller: _cvv,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                obscureText: true,
                                autofillHints: const [
                                  AutofillHints.creditCardSecurityCode,
                                ],
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(
                                    _brand == 'Amex' ? 4 : 3,
                                  ),
                                ],
                                onSubmitted: (_) => _submit(),
                                style: bigText,
                                decoration: _decoration(
                                  context,
                                  hint: 'CVV',
                                  error: _cvvError(),
                                  suffix: Icon(
                                    Icons.credit_card_outlined,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Icon(
                              Icons.lock_outline,
                              size: 16,
                              color: cs.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Only the card type and last 4 digits are kept with your order. The full number and CVV are never saved.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: SizedBox(
                    width: double.infinity,
                    height: 62,
                    child: FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: Citrus.forest,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: cs.surfaceContainerHighest,
                        disabledForegroundColor: cs.onSurface.withAlpha(110),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      child: const Text('Add card'),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Visa / Mastercard / Amex badges. The one that matches the typed number is
/// shown in full colour, the others fade.
class _BrandLogos extends StatelessWidget {
  const _BrandLogos({required this.active});
  final String active;

  @override
  Widget build(BuildContext context) {
    Widget fade(String brand, Widget child) => AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: active.isEmpty || active == brand ? 1 : 0.25,
          child: child,
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        fade('Visa', const CardBrandBadge('Visa')),
        const SizedBox(width: 6),
        fade('Mastercard', const CardBrandBadge('Mastercard')),
        const SizedBox(width: 6),
        fade('Amex', const CardBrandBadge('Amex')),
      ],
    );
  }
}

/// A small drawn logo for a card brand (no image files needed).
class CardBrandBadge extends StatelessWidget {
  const CardBrandBadge(this.brand, {super.key, this.height = 24});
  final String brand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final w = height * 1.55;
    switch (brand) {
      case 'Visa':
        return Container(
          width: w,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFFD9D9D9)),
          ),
          child: brandText('VISA', const Color(0xFF1A3FA0), height * 0.42, italic: true),
        );
      case 'Mastercard':
        return Container(
          width: w,
          height: height,
          decoration: BoxDecoration(
            color: const Color(0xFF2B2B38),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.translate(
                offset: Offset(-height * 0.2, 0),
                child: _dot(const Color(0xFFEB001B), height * 0.6),
              ),
              Transform.translate(
                offset: Offset(height * 0.2, 0),
                child: _dot(const Color(0xFFF79E1B).withAlpha(235), height * 0.6),
              ),
            ],
          ),
        );
      case 'Amex':
        return Container(
          width: w,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF1F72CD),
            borderRadius: BorderRadius.circular(4),
          ),
          child: brandText('AMEX', Colors.white, height * 0.36),
        );
      default:
        return Container(
          width: w,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(Icons.credit_card, size: height * 0.7),
        );
    }
  }

  static Widget _dot(Color c, double d) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );

  // Brand names are never translated, so this uses the plain Material Text.
  static Widget brandText(String t, Color c, double size, {bool italic = false}) =>
      _Plain(t, c, size, italic);
}

class _Plain extends StatelessWidget {
  const _Plain(this.t, this.c, this.size, this.italic);
  final String t;
  final Color c;
  final double size;
  final bool italic;

  @override
  Widget build(BuildContext context) => DefaultTextStyle.merge(
        style: TextStyle(
          color: c,
          fontSize: size,
          fontWeight: FontWeight.w900,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          letterSpacing: 0.3,
        ),
        child: _RawText(t),
      );
}

class _RawText extends StatelessWidget {
  const _RawText(this.t);
  final String t;
  @override
  Widget build(BuildContext context) => RichText(
        text: TextSpan(text: t, style: DefaultTextStyle.of(context).style),
      );
}
