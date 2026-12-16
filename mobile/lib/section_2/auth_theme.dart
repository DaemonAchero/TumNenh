import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Palette, typography, design-canvas metrics and reusable widgets for the
/// Section 2 authentication screens.
///
/// The mock-up is drawn on a 430 x 932 frame. Every measurement below is in
/// those design pixels; [AuthDesignScope] scales the whole canvas uniformly so
/// the layout keeps the same proportions on any phone width.
class AuthTheme {
  AuthTheme._();

  // ---------------------------------------------------------------------------
  // Colours sampled from the mock-up.
  // ---------------------------------------------------------------------------
  static const Color white = Color(0xFFFFFFFF);
  static const Color canvas = Color(0xFFEEEEEE);
  static const Color fieldFill = Color(0xFFEEEEEE);
  static const Color black = Color(0xFF000000);
  static const Color buttonBlack = Color(0xFF1C1C1C);
  static const Color green = Color(0xFF91ED1E);
  static const Color buttonGrey = Color(0xFFD7D7D7);
  static const Color indicatorGrey = Color(0xFFD7D7D7);
  static const Color iconGrey = Color(0xFF9F9F9F);
  static const Color eyeGrey = Color(0xFFB3B3B3);
  static const Color hintText = Color(0xFF7F7A7A);
  static const Color bodyText = Color(0xFF3E3C3C);
  static const Color mediumText = Color(0xFF4A4848);
  static const Color footerText = Color(0xFF8E8D8D);
  static const Color linkText = Color(0xFF474444);
  static const Color dividerLine = Color(0xFFEFEDED);

  // ---------------------------------------------------------------------------
  // Design canvas (Figma frame: 430 x 932).
  // ---------------------------------------------------------------------------
  static const double designWidth = 430;
  static const double designHeight = 932;

  /// On tablets / desktop windows the canvas stops growing and is centred, so
  /// the auth screens keep phone proportions instead of becoming huge.
  static const double maxCanvasWidth = 480;

  static const double cardTop = 16.5;
  static const double cardSide = 11.5;
  static const double cardWidth = designWidth - cardSide * 2; // 407
  static const double cardRadius = 32;
  static const double footerHeight = 81;

  static const double fieldWidth = 368;
  static const double fieldHeight = 52;
  static const double fieldRadius = 26;

  static const double buttonWidth = 360;
  static const double buttonHeight = 50;
  static const double buttonRadius = 25;

  static const double dividerWidth = 320;

  /// The logo, indicator, headings, "Forgot Password?" and divider sit a few
  /// pixels right of the card centre in the mock-up; fields and buttons stay
  /// centred.
  static const double topGroupOffset = 6;
  static const double logoOffset = 4;
  static const double indicatorOffset = 8.5;
  static const double forgotOffset = 7;
  static const double dividerOffset = 7.0;

  static const String fontFamily = 'Inter';

  // ---------------------------------------------------------------------------
  // Typography.
  // ---------------------------------------------------------------------------
  static const TextStyle titleStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 31,
    fontWeight: FontWeight.w600,
    height: 1.0,
    letterSpacing: -0.6,
    color: black,
  );

  static const TextStyle subtitleStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: -0.1,
    color: bodyText,
  );

  static const TextStyle hintStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.2,
    color: hintText,
  );

  static const TextStyle inputStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.2,
    color: buttonBlack,
  );

  static const TextStyle forgotStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: -0.05,
    color: mediumText,
  );

  static const TextStyle buttonStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0.05,
  );

  static const TextStyle dividerStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.9,
    fontWeight: FontWeight.w500,
    height: 1.2,
    color: bodyText,
  );

  static const TextStyle footerStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.2,
    fontWeight: FontWeight.w400,
    height: 1.25,
    letterSpacing: -0.07,
    color: footerText,
  );

  static const TextStyle footerLinkStyle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11.2,
    fontWeight: FontWeight.w500,
    height: 1.25,
    letterSpacing: -0.07,
    color: linkText,
    decoration: TextDecoration.underline,
    decorationColor: linkText,
    decorationThickness: 1.1,
  );
}

/// Lays a page out on the 430 x 932 design canvas and scales it uniformly to
/// the available width. If the viewport is shorter than the design (or the
/// keyboard is open) the page becomes vertically scrollable.
class AuthDesignScope extends StatelessWidget {
  const AuthDesignScope({super.key, required this.builder});

  /// Receives the (possibly taller) design height so the card can stretch on
  /// tall screens while the footer stays pinned to the bottom.
  final Widget Function(BuildContext context, double designHeight) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final double maxScale =
            AuthTheme.maxCanvasWidth / AuthTheme.designWidth;
        final double scale = width <= 0
            ? 1.0
            : (width / AuthTheme.designWidth).clamp(0.0, maxScale).toDouble();
        final double designHeight = (constraints.maxHeight / scale)
            .clamp(AuthTheme.designHeight, double.infinity)
            .toDouble();
        final double canvasWidth = AuthTheme.designWidth * scale;
        final double canvasHeight = designHeight * scale;

        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: SizedBox(
            width: width,
            height: canvasHeight,
            child: Center(
              child: SizedBox(
                width: canvasWidth,
                height: canvasHeight,
                child: FittedBox(
                  fit: BoxFit.fill,
                  alignment: Alignment.topLeft,
                  child: SizedBox(
                    width: AuthTheme.designWidth,
                    height: designHeight,
                    child: MediaQuery.withNoTextScaling(
                      child: builder(context, designHeight),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// Logo
// -----------------------------------------------------------------------------

/// Green mascot logo shown at the top of both auth screens.
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _AuthLogoPainter()),
    );
  }
}

class _AuthLogoPainter extends CustomPainter {
  const _AuthLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);

    final RRect tile = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 48, 48),
      const Radius.circular(11),
    );
    canvas.drawRRect(tile, Paint()..color = AuthTheme.green);

    // Fluffy white mascot traced from the mock-up. It sits a touch right of
    // the tile centre, just like in the design.
    canvas.save();
    canvas.translate(1.0, 0);

    final Paint whitePaint = Paint()..color = AuthTheme.white;

    // Two small crescent horns behind the head.
    final Path rightHorn = Path()
      ..moveTo(29.8, 15.0)
      ..quadraticBezierTo(32.2, 13.7, 35.3, 14.4)
      ..quadraticBezierTo(36.5, 15.3, 34.9, 16.6)
      ..quadraticBezierTo(33.8, 17.7, 31.6, 18.9)
      ..close();
    final Path leftHorn = Path()
      ..moveTo(18.2, 15.0)
      ..quadraticBezierTo(15.8, 13.7, 12.7, 14.4)
      ..quadraticBezierTo(11.5, 15.3, 13.1, 16.6)
      ..quadraticBezierTo(14.2, 17.7, 16.4, 18.9)
      ..close();
    canvas.drawPath(rightHorn, whitePaint);
    canvas.drawPath(leftHorn, whitePaint);

    final Path body = Path()
      ..moveTo(24.0, 10.4)
      ..quadraticBezierTo(25.6, 10.4, 26.4, 11.9)
      ..quadraticBezierTo(28.8, 12.3, 30.3, 14.5)
      // Right fluffy side.
      ..quadraticBezierTo(32.4, 16.0, 33.4, 18.8)
      ..quadraticBezierTo(35.0, 20.4, 34.8, 22.2)
      ..quadraticBezierTo(36.3, 24.0, 35.6, 26.0)
      ..quadraticBezierTo(36.5, 28.0, 35.5, 30.0)
      ..quadraticBezierTo(36.1, 32.2, 35.2, 34.0)
      ..quadraticBezierTo(35.5, 36.4, 34.2, 38.0)
      // Right foot, then the small notch between the feet.
      ..quadraticBezierTo(34.2, 39.8, 32.8, 40.4)
      ..quadraticBezierTo(30.2, 41.0, 28.4, 40.4)
      ..quadraticBezierTo(27.2, 39.6, 26.9, 38.8)
      ..quadraticBezierTo(24.0, 38.2, 21.1, 38.8)
      // Left foot.
      ..quadraticBezierTo(20.8, 39.6, 19.6, 40.4)
      ..quadraticBezierTo(17.8, 41.0, 15.2, 40.4)
      ..quadraticBezierTo(13.8, 39.8, 13.8, 38.0)
      // Left fluffy side.
      ..quadraticBezierTo(12.5, 36.4, 12.8, 34.0)
      ..quadraticBezierTo(11.9, 32.2, 12.5, 30.0)
      ..quadraticBezierTo(11.5, 28.0, 12.4, 26.0)
      ..quadraticBezierTo(11.7, 24.0, 13.2, 22.2)
      ..quadraticBezierTo(13.0, 20.4, 14.6, 18.8)
      ..quadraticBezierTo(15.6, 16.0, 17.7, 14.5)
      ..quadraticBezierTo(19.2, 12.3, 21.6, 11.9)
      ..quadraticBezierTo(22.4, 10.4, 24.0, 10.4)
      ..close();

    canvas.drawPath(body, whitePaint);

    // Face: two distinct eyes joined by a wide, shallow smile.
    const Color faceColor = Color(0xFF6A6A6A);
    final Paint facePaint = Paint()..color = faceColor;
    canvas.drawCircle(const Offset(18.4, 20.2), 1.55, facePaint);
    canvas.drawCircle(const Offset(29.6, 20.2), 1.55, facePaint);

    final Paint smilePaint = Paint()
      ..color = faceColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final Path smile = Path()
      ..moveTo(19.6, 22.2)
      ..cubicTo(21.0, 24.1, 27.0, 24.1, 28.4, 22.2);
    canvas.drawPath(smile, smilePaint);

    // Little tongue / chin mark.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(24, 25.7), width: 3.2, height: 2.5),
      Paint()..color = const Color(0xFF7B7B7B),
    );

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AuthLogoPainter oldDelegate) => false;
}

// -----------------------------------------------------------------------------
// Page indicator ("slide tab")
// -----------------------------------------------------------------------------

/// Three-step slide indicator shown below the logo.
///
/// The active step grows into a green pill while the other two stay grey dots.
/// Changing [activeIndex] animates the pill smoothly to its new position.
class AuthPageIndicator extends StatelessWidget {
  const AuthPageIndicator({
    super.key,
    this.activeIndex = 2,
    this.steps = 3,
    this.duration = const Duration(milliseconds: 320),
    this.curve = Curves.easeOutCubic,
  });

  final int activeIndex;
  final int steps;
  final Duration duration;
  final Curve curve;

  static const double dotWidth = 11;
  static const double activeWidth = 37;
  static const double height = 8;
  static const double gap = 5.5;
  static const double totalWidth = activeWidth + dotWidth * 2 + gap * 2;

  @override
  Widget build(BuildContext context) {
    final int safeIndex = activeIndex.clamp(0, steps - 1);
    return Semantics(
      label: 'Step ${safeIndex + 1} of $steps',
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: safeIndex.toDouble()),
          duration: duration,
          curve: curve,
          builder: (context, value, _) {
            final List<Widget> segments = <Widget>[];
            for (int i = 0; i < steps; i++) {
              final double weight = (1 - (value - i).abs()).clamp(0.0, 1.0);
              final double width = dotWidth + (activeWidth - dotWidth) * weight;
              final Color color = Color.lerp(
                AuthTheme.indicatorGrey,
                AuthTheme.green,
                weight,
              )!;
              segments.add(
                Padding(
                  padding: EdgeInsets.only(right: i == steps - 1 ? 0 : gap),
                  child: Container(
                    key: ValueKey<String>('auth-indicator-segment-$i'),
                    width: width,
                    height: height,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(height / 2),
                    ),
                  ),
                ),
              );
            }
            return Row(mainAxisSize: MainAxisSize.min, children: segments);
          },
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Icons
// -----------------------------------------------------------------------------

/// Filled grey envelope used as the leading icon for the e-mail fields.
class EnvelopeIcon extends StatelessWidget {
  const EnvelopeIcon({
    super.key,
    this.size = 17,
    this.color = AuthTheme.iconGrey,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 14 / 17,
      child: CustomPaint(painter: _EnvelopePainter(color)),
    );
  }
}

class _EnvelopePainter extends CustomPainter {
  const _EnvelopePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final RRect body = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      Radius.circular(w * 0.12),
    );
    canvas.drawRRect(body, Paint()..color = color);

    final Paint flap = Paint()
      ..color = AuthTheme.fieldFill
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Path v = Path()
      ..moveTo(w * 0.09, h * 0.12)
      ..lineTo(w * 0.50, h * 0.56)
      ..lineTo(w * 0.91, h * 0.12);
    canvas.drawPath(v, flap);
  }

  @override
  bool shouldRepaint(covariant _EnvelopePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Rounded-square keyhole icon used by the Sign Up password field.
class KeyholeIcon extends StatelessWidget {
  const KeyholeIcon({
    super.key,
    this.size = 15,
    this.color = AuthTheme.iconGrey,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _KeyholePainter(color)),
    );
  }
}

class _KeyholePainter extends CustomPainter {
  const _KeyholePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width;
    final RRect box = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, s, s),
      Radius.circular(s * 0.13),
    );
    canvas.drawRRect(box, Paint()..color = color);

    final Paint cut = Paint()..color = AuthTheme.fieldFill;
    canvas.drawCircle(Offset(s * 0.5, s * 0.38), s * 0.13, cut);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(s * 0.44, s * 0.40, s * 0.56, s * 0.74),
        Radius.circular(s * 0.06),
      ),
      cut,
    );
  }

  @override
  bool shouldRepaint(covariant _KeyholePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Closed / open eye toggle shown at the end of the Sign Up password field.
class PasswordEyeIcon extends StatelessWidget {
  const PasswordEyeIcon({super.key, required this.visible, this.size = 16});

  /// Whether the password is currently visible (open eye) or hidden
  /// (closed eye, as drawn in the mock-up).
  final bool visible;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _EyePainter(visible)),
    );
  }
}

class _EyePainter extends CustomPainter {
  const _EyePainter(this.visible);

  final bool visible;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = AuthTheme.eyeGrey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.45
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (!visible) {
      // Closed eye with three small lashes, matching the mock-up.
      final Path lid = Path()
        ..moveTo(w * 0.10, h * 0.42)
        ..quadraticBezierTo(w * 0.50, h * 0.80, w * 0.90, h * 0.42);
      canvas.drawPath(lid, stroke);

      final Path lashes = Path()
        ..moveTo(w * 0.28, h * 0.64)
        ..lineTo(w * 0.22, h * 0.82)
        ..moveTo(w * 0.50, h * 0.72)
        ..lineTo(w * 0.50, h * 0.90)
        ..moveTo(w * 0.72, h * 0.64)
        ..lineTo(w * 0.78, h * 0.82);
      canvas.drawPath(lashes, stroke);
      return;
    }

    final Path eye = Path()
      ..moveTo(w * 0.08, h * 0.52)
      ..quadraticBezierTo(w * 0.50, h * 0.12, w * 0.92, h * 0.52)
      ..quadraticBezierTo(w * 0.50, h * 0.92, w * 0.08, h * 0.52)
      ..close();
    canvas.drawPath(eye, stroke);
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.52),
      w * 0.12,
      Paint()..color = AuthTheme.eyeGrey,
    );
  }

  @override
  bool shouldRepaint(covariant _EyePainter oldDelegate) =>
      oldDelegate.visible != visible;
}

// -----------------------------------------------------------------------------
// Text field
// -----------------------------------------------------------------------------

/// Rounded grey pill text field used across the auth screens.
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.leading,
    this.trailing,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.autofillHints,
    this.borderRadius,
    this.contentLeftPadding,
    this.contentRightPadding,
    this.enableSuggestions = true,
    this.autocorrect = true,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String hint;
  final Widget? leading;
  final Widget? trailing;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final BorderRadius? borderRadius;
  final double? contentLeftPadding;
  final double? contentRightPadding;
  final bool enableSuggestions;
  final bool autocorrect;
  final TextCapitalization textCapitalization;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius =
        widget.borderRadius ?? BorderRadius.circular(AuthTheme.fieldRadius);
    final double leftPadding =
        widget.contentLeftPadding ?? (widget.leading == null ? 28.5 : 19.0);
    final double rightPadding =
        widget.contentRightPadding ?? (widget.trailing == null ? 18.0 : 12.0);

    return SizedBox(
      height: AuthTheme.fieldHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AuthTheme.fieldFill,
          borderRadius: radius,
          border: Border.all(
            color: _focusNode.hasFocus ? AuthTheme.green : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(left: leftPadding, right: rightPadding),
          child: Row(
            children: <Widget>[
              if (widget.leading != null) ...<Widget>[
                SizedBox(
                  width: 18,
                  height: 18,
                  child: Center(child: widget.leading),
                ),
                const SizedBox(width: 20),
              ],
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  obscureText: widget.obscureText,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.textInputAction,
                  onSubmitted: widget.onSubmitted,
                  autofillHints: widget.autofillHints,
                  enableSuggestions: widget.enableSuggestions,
                  autocorrect: widget.autocorrect,
                  textCapitalization: widget.textCapitalization,
                  style: AuthTheme.inputStyle,
                  cursorColor: AuthTheme.buttonBlack,
                  cursorWidth: 1.4,
                  textAlignVertical: TextAlignVertical.center,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    isDense: true,
                    border: InputBorder.none,
                    hintText: widget.hint,
                    hintStyle: AuthTheme.hintStyle,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (widget.trailing != null) ...<Widget>[
                const SizedBox(width: 6),
                SizedBox(
                  width: 24,
                  height: AuthTheme.fieldHeight,
                  child: Center(child: widget.trailing),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Buttons
// -----------------------------------------------------------------------------

/// Pill button used for "Continue" (black) and the secondary action (grey).
class AuthButton extends StatelessWidget {
  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(AuthTheme.buttonRadius);
    return SizedBox(
      width: AuthTheme.buttonWidth,
      height: AuthTheme.buttonHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: const <BoxShadow>[
            BoxShadow(color: Color(0x30000000), blurRadius: 7, spreadRadius: 0),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            color: primary ? AuthTheme.buttonBlack : AuthTheme.buttonGrey,
            child: InkWell(
              onTap: onPressed,
              splashColor: Colors.white.withValues(alpha: 0.12),
              highlightColor: Colors.white.withValues(alpha: 0.06),
              child: Center(
                child: Text(
                  label,
                  style: AuthTheme.buttonStyle.copyWith(
                    color: primary ? AuthTheme.white : AuthTheme.mediumText,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Text-only tappable label (used for "Forgot Password?").
class AuthTextAction extends StatelessWidget {
  const AuthTextAction({
    super.key,
    required this.label,
    required this.onTap,
    this.style,
  });

  final String label;
  final VoidCallback? onTap;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(label, style: style ?? AuthTheme.forgotStyle),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Divider
// -----------------------------------------------------------------------------

/// Thin divider with a centred label ("Don’t have account?").
class LabelDivider extends StatelessWidget {
  const LabelDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AuthTheme.dividerWidth,
      height: 20,
      child: Row(
        children: <Widget>[
          const Expanded(child: _HairLine()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9),
            child: Text(label, style: AuthTheme.dividerStyle),
          ),
          const Expanded(child: _HairLine()),
        ],
      ),
    );
  }
}

class _HairLine extends StatelessWidget {
  const _HairLine();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 1.2,
      child: ColoredBox(color: AuthTheme.dividerLine),
    );
  }
}

// -----------------------------------------------------------------------------
// Terms footer
// -----------------------------------------------------------------------------

/// Legal footer with tappable "Term Sheet," and "Privacy Policy" links.
class TermsFooter extends StatefulWidget {
  const TermsFooter({super.key, this.onTermSheetTap, this.onPrivacyPolicyTap});

  final VoidCallback? onTermSheetTap;
  final VoidCallback? onPrivacyPolicyTap;

  @override
  State<TermsFooter> createState() => _TermsFooterState();
}

class _TermsFooterState extends State<TermsFooter> {
  late final TapGestureRecognizer _termSheetRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termSheetRecognizer = TapGestureRecognizer()
      ..onTap = widget.onTermSheetTap;
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = widget.onPrivacyPolicyTap;
  }

  @override
  void didUpdateWidget(covariant TermsFooter oldWidget) {
    super.didUpdateWidget(oldWidget);
    _termSheetRecognizer.onTap = widget.onTermSheetTap;
    _privacyRecognizer.onTap = widget.onPrivacyPolicyTap;
  }

  @override
  void dispose() {
    _termSheetRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: AuthTheme.footerStyle,
        children: <InlineSpan>[
          const TextSpan(
            text: 'By clicking “Continue”, I have read and agree\nwith the ',
          ),
          TextSpan(
            text: 'Term Sheet,',
            style: AuthTheme.footerLinkStyle,
            recognizer: _termSheetRecognizer,
          ),
          const TextSpan(text: ' '),
          TextSpan(
            text: 'Privacy Policy',
            style: AuthTheme.footerLinkStyle,
            recognizer: _privacyRecognizer,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
