import 'package:flutter/material.dart';

/// Text that must read left-to-right even in Arabic: signed amounts
/// ("-$12.50"), the stock buttons ("-10"), phone numbers ("+961 3 123 456")
/// and emails. In a right-to-left layout a leading sign or "+" would
/// otherwise jump to the far end ("$12.50-").
///
/// It keeps the surrounding alignment: by default it sits at the start of
/// the layout (the right edge in Arabic), as a normal [Text] would.
///
/// Use it for the number alone, not for a sentence around it: in an Arabic
/// sentence such as "صافي: -$5", only "-$5" belongs in an [LtrText].
class LtrText extends StatelessWidget {
  const LtrText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Text(
      data,
      textDirection: TextDirection.ltr,
      // Start/end of the *layout*, not of the left-to-right text.
      textAlign: switch (textAlign ?? TextAlign.start) {
        TextAlign.start => rtl ? TextAlign.right : TextAlign.left,
        TextAlign.end => rtl ? TextAlign.left : TextAlign.right,
        final align => align,
      },
      style: style,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// The sign-out icon, pointing out of the door in both directions: it is
/// mirrored in right-to-left layouts, as Material advises for exit icons.
class LogoutIcon extends StatelessWidget {
  const LogoutIcon({super.key});

  @override
  Widget build(BuildContext context) => Transform.flip(
    flipX: Directionality.of(context) == TextDirection.rtl,
    child: const Icon(Icons.logout),
  );
}

/// [text] kept left-to-right inside a sentence, e.g. the "−$9.00" in an
/// Arabic sentence, which would otherwise show its minus at the far end.
/// Wrapped in Unicode isolate marks only in right-to-left layouts, so
/// English text is unchanged.
String ltrInline(BuildContext context, String text) =>
    Directionality.of(context) == TextDirection.rtl
    ? '\u2066$text\u2069'
    : text;
