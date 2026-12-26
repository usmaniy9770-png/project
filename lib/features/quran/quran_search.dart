import '../../core/data/quran_repository.dart';

/// Tutuq belgisi (' ʻ ʼ ‘ ’ ` va h.k.), tire, bo'shliq va katta-kichik harf
/// farqini yo'qotadi: "Ra'd", "raʼd", "RAD" — bir xil.
String normalizeSurahQuery(String s) => s.toLowerCase().replaceAll(
  RegExp('[\'"`\u00B4\u02B9-\u02BF\u2018-\u201F\u2032\uFF07\\-\\s.]'),
  '',
);

/// Raqam, o'zbekcha nom yoki manbadagi nom bo'yicha. Bo'sh so'rov — hammasi.
List<Surah> searchSurahs(List<Surah> all, String query) {
  final q = normalizeSurahQuery(query);
  if (q.isEmpty) return query.trim().isEmpty ? all : const [];
  if (int.tryParse(q) != null) {
    return [
      for (final s in all)
        if ('${s.number}'.startsWith(q)) s,
    ];
  }
  final starts = <Surah>[], rest = <Surah>[];
  for (final s in all) {
    final name = normalizeSurahQuery(s.name);
    if (name.startsWith(q)) {
      starts.add(s);
    } else if (name.contains(q) ||
        normalizeSurahQuery(s.sourceName).contains(q)) {
      rest.add(s);
    }
  }
  return [...starts, ...rest];
}
