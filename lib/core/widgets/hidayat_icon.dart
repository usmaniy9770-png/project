import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// 3D rangli ikonkalar. Manba: design/07-3d-ikonka-tizimi.md.
/// Fayllar: assets/icons/ (design/prototype/icons.svg dan olingan).
enum HidayatIconId {
  home('ic-home'),
  prayer('ic-prayer'),
  qibla('ic-qibla'),
  zikr('ic-zikr'),
  calendar('ic-cal'),
  asmaHusna('ic-asma'),
  quran('ic-quran'),
  dua('ic-dua'),
  salah('ic-salah'),
  wudu('ic-wudu'),
  more('ic-more');

  const HidayatIconId(this.asset);
  final String asset;
  String get path => 'assets/icons/$asset.svg';
}

class HidayatIcon extends StatelessWidget {
  const HidayatIcon(
    this.id, {
    super.key,
    this.size = 56,
    this.grayscale = false,
    this.semanticLabel,
  });

  final HidayatIconId id;
  final double size;

  /// Nofaol holat (bottom navigation): rangsiz va xiraroq.
  final bool grayscale;

  /// Berilmasa ikonka dekorativ deb hisoblanadi va screen reader'dan yashiriladi
  /// (yoniga matnli yorliq qo'yilgan bo'lishi kerak).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    Widget icon = SvgPicture.asset(id.path, width: size, height: size);

    if (grayscale) {
      icon = Opacity(
        opacity: 0.5,
        child: ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.2126, 0.7152, 0.0722, 0, 0, //
            0.2126, 0.7152, 0.0722, 0, 0,
            0.2126, 0.7152, 0.0722, 0, 0,
            0, 0, 0, 1, 0,
          ]),
          child: icon,
        ),
      );
    }

    if (semanticLabel == null) {
      return ExcludeSemantics(child: icon);
    }
    return Semantics(
      label: semanticLabel,
      image: true,
      child: ExcludeSemantics(child: icon),
    );
  }
}
