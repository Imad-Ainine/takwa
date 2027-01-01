import 'package:flutter/widgets.dart';

import 'islamic_glyph_catalog.dart';

/// A [Text] that draws the emoji listed in [kEmojiIcon3d] as inline 3D
/// artwork instead of colour text. Any other character is drawn as text, and
/// a string with no mapped emoji renders exactly like [Text].
///
/// The artwork is sized to the text it sits in, so a line with an emoji keeps
/// its height. Use it only where the string is drawn by a widget. Native
/// notification text and overlay strings cannot contain images and must stay
/// as plain [Text].
class EmojiText extends StatelessWidget {
  const EmojiText(
    this.text, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaler,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
  });

  final String text;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final TextScaler? textScaler;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;

  @override
  Widget build(BuildContext context) {
    final spans = _splitEmoji(text);
    final hasArt = spans.any((s) => s.asset != null);
    if (!hasArt) {
      return Text(
        text,
        style: style,
        strutStyle: strutStyle,
        textAlign: textAlign,
        textDirection: textDirection,
        locale: locale,
        softWrap: softWrap,
        overflow: overflow,
        textScaler: textScaler,
        maxLines: maxLines,
        semanticsLabel: semanticsLabel,
        textWidthBasis: textWidthBasis,
        textHeightBehavior: textHeightBehavior,
      );
    }

    final effective = DefaultTextStyle.of(context).style.merge(style);
    final size = effective.fontSize ?? 14;
    final art = size * 1.2;

    return Text.rich(
      TextSpan(
        children: [
          for (final span in spans)
            if (span.asset != null)
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Image.asset(
                  span.asset!,
                  width: art,
                  height: art,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                  // The text around the image is what a reader needs.
                  excludeFromSemantics: true,
                  errorBuilder: (ctx, error, stack) => Text(span.text),
                ),
              )
            else
              TextSpan(text: span.text),
        ],
      ),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      textScaler: textScaler,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
    );
  }
}

class _Piece {
  const _Piece(this.text, this.asset);
  final String text;
  final String? asset;
}

/// Splits [input] into text runs and mapped emoji. A variation selector
/// (U+FE0F) that follows a mapped emoji is consumed with it.
List<_Piece> _splitEmoji(String input) {
  final pieces = <_Piece>[];
  final buffer = StringBuffer();
  final runes = input.runes.toList();

  var i = 0;
  while (i < runes.length) {
    final rune = runes[i];
    final key = String.fromCharCodes([rune]);
    final entry = kEmojiIcon3d[key];
    if (entry != null) {
      if (buffer.isNotEmpty) {
        pieces.add(_Piece(buffer.toString(), null));
        buffer.clear();
      }
      pieces.add(_Piece(key, entry.source.asset));
      i++;
      if (i < runes.length && runes[i] == 0xfe0f) i++;
      continue;
    }
    buffer.writeCharCode(rune);
    i++;
  }
  if (buffer.isNotEmpty) pieces.add(_Piece(buffer.toString(), null));
  return pieces;
}
