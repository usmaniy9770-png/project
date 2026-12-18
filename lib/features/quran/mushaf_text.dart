import 'dart:ui' show BoxHeightStyle;
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_typography.dart';
import '../../core/util/dates.dart';

/// Oyat matni uslubi: 2.1 qator balandligi, harf oralig'i 0, yo'g'onlashtirilmaydi.
TextStyle ayahStyle(double px, Color ink) => AppTypography.arDua.copyWith(
  fontSize: px,
  height: 2.1,
  color: ink,
  locale: const Locale('ar'),
);

/// Eng uzun so'zning kengligi (em, Amiri). Yozuv shundan kattalashsa so'z
/// o'rtasidan uziladi va harflar bog'lanishi buziladi — test tekshiradi.
const longestWordEm = 5.6;

/// Katta sura bo'laklarga (butun oyatlar) bo'linadi: ro'yxat faqat ko'rinib
/// turganini chizadi. [first], [last] — oyat raqamlari, ikkalasi ham kiradi.
List<({int first, int last})> mushafChunks(
  List<String> verses, {
  int maxChars = 1500,
}) {
  final out = <({int first, int last})>[];
  var first = 1, len = 0;
  for (var i = 0; i < verses.length; i++) {
    if (len > 0 && len + verses[i].length > maxChars) {
      out.add((first: first, last: i));
      first = i + 1;
      len = 0;
    }
    len += verses[i].length;
  }
  out.add((first: first, last: verses.length));
  return out;
}

/// Bitta bo'lak matni va undagi oyat joylari.
class MushafLayout {
  MushafLayout({
    required this.first,
    required List<String> texts,
    required TextStyle style,
    required Color markerColor,
    Color? Function(int verse)? background,
    List<GestureRecognizer>? markers,
  }) {
    var at = 0;
    final children = <InlineSpan>[];
    for (var i = 0; i < texts.length; i++) {
      final v = first + i;
      final bg = background?.call(v);
      starts.add(at);
      // Raqam oyatdan ajralib keyingi qatorga tushmasin: NBSP.
      final body = '${texts[i]}\u00A0';
      final mark = '\u06DD${arabicDigits(v)}';
      children
        ..add(
          TextSpan(
            text: body,
            style: TextStyle(backgroundColor: bg),
          ),
        )
        ..add(
          TextSpan(
            text: mark,
            semanticsLabel: '$v-oyat',
            recognizer: markers?[i],
            style: TextStyle(color: markerColor, backgroundColor: bg),
          ),
        );
      at += body.length;
      markStarts.add(at);
      at += mark.length;
      if (i < texts.length - 1) children.add(const TextSpan(text: ' '));
      at++;
    }
    span = TextSpan(style: style, children: children);
  }

  final int first;
  final starts = <int>[];
  final markStarts = <int>[];
  late final TextSpan span;

  int verseAt(int offset) {
    var i = starts.length - 1;
    while (i > 0 && starts[i] > offset) {
      i--;
    }
    return first + i;
  }

  /// [verse] boshlangan qatorning yuqori cheti.
  double topOf(int verse, double width) {
    final p = TextPainter(
      text: span,
      textAlign: TextAlign.justify,
      textDirection: TextDirection.rtl,
    )..layout(maxWidth: width);
    final s = starts[verse - first];
    final boxes = p.getBoxesForSelection(
      TextSelection(baseOffset: s, extentOffset: s + 4),
      boxHeightStyle: BoxHeightStyle.max,
    );
    final top = boxes.isEmpty ? 0.0 : boxes.first.top;
    p.dispose();
    return top;
  }
}

/// Mushaf bo'lagi: oyat raqami bosilsa yoki oyat uzoq bosilsa [onVerse].
class MushafChunk extends StatefulWidget {
  const MushafChunk({
    super.key,
    required this.first,
    required this.texts,
    required this.style,
    required this.markerColor,
    required this.background,
    required this.onVerse,
  });

  final int first;
  final List<String> texts;
  final TextStyle style;
  final Color markerColor;
  final Color? Function(int verse) background;
  final ValueChanged<int> onVerse;

  @override
  State<MushafChunk> createState() => MushafChunkState();
}

class MushafChunkState extends State<MushafChunk> {
  final _text = GlobalKey();
  List<TapGestureRecognizer> _taps = const [];
  late MushafLayout _layout;

  void _disposeTaps() {
    for (final t in _taps) {
      t.dispose();
    }
  }

  @override
  void dispose() {
    _disposeTaps();
    super.dispose();
  }

  RenderParagraph get _paragraph =>
      _text.currentContext!.findRenderObject()! as RenderParagraph;

  /// Bo'lak ichidagi [dy] balandlikdagi qator oyati. Qatorda bir necha oyat
  /// bo'lsa: [current] shu yerda bo'lsa — o'zi, bo'lmasa qatorda boshlangan
  /// birinchisi (oldingi oyatning oxiri emas).
  int verseAtY(double dy, {int? current}) {
    final p = _paragraph;
    final y = dy.clamp(0.0, p.size.height - 1);
    int at(double x) => p.getPositionForOffset(Offset(x, y)).offset;
    final start = at(p.size.width - 1);
    final from = _layout.verseAt(start);
    // Qator oxiridagi o'rin keyingi qator boshiga teng bo'lishi mumkin.
    final to = _layout.verseAt(math.max(start, at(1) - 1));
    if (current != null && current >= from && current <= to) return current;
    return math.min(from + 1, to);
  }

  @override
  Widget build(BuildContext context) {
    _disposeTaps();
    _taps = [
      for (var i = 0; i < widget.texts.length; i++)
        TapGestureRecognizer()..onTap = () => widget.onVerse(widget.first + i),
    ];
    _layout = MushafLayout(
      first: widget.first,
      texts: widget.texts,
      style: widget.style,
      markerColor: widget.markerColor,
      background: widget.background,
      markers: _taps,
    );
    return GestureDetector(
      excludeFromSemantics: true,
      onLongPressStart: (d) => widget.onVerse(
        _layout.verseAt(
          _paragraph.getPositionForOffset(d.localPosition).offset,
        ),
      ),
      child: RichText(
        key: _text,
        text: _layout.span,
        textAlign: TextAlign.justify,
        textDirection: TextDirection.rtl,
      ),
    );
  }
}

/// Haqiqiy piksel o'lchami: foydalanuvchi o'lchami x tizim yozuv o'lchami, lekin
/// eng uzun so'z qatorga sig'adigan darajada.
double ayahPx(BuildContext context, double size, double width) {
  final px = MediaQuery.textScalerOf(context).scale(size);
  final cap = width / longestWordEm;
  return px < cap ? px : cap;
}
