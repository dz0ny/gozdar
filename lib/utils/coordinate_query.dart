import 'package:latlong2/latlong.dart';

/// Reads WGS84 coordinates the way the Google Maps search field does,
/// latitude first unless the hemisphere letters say otherwise:
///
/// * decimal degrees: `46.0511, 14.5051`, also `46,0511 14,5051`
/// * degrees and minutes: `46 3.066, 14 30.306`
/// * degrees, minutes, seconds: `46°03'04.0"N 14°30'18.4"E`
///
/// Returns null for anything else. Two bare whole numbers are null too: in
/// the search field `1650 1000` is a KO code and a parcel number.
LatLng? parseCoordinates(String input) {
  var s = input.trim().toUpperCase();
  if (s.startsWith('(') && s.endsWith(')')) s = s.substring(1, s.length - 1);
  s = s
      .replaceAll(RegExp('[’‘′ʹ´`]'), "'")
      .replaceAll(RegExp('[”“″]'), '"')
      .replaceAll("''", '"')
      .replaceAll(RegExp('[º˚]'), '°')
      .replaceAll('−', '-');
  // Without a point, a comma between two digits is the decimal comma.
  if (!s.contains('.')) {
    s = s.replaceAllMapped(RegExp(r'(\d),(\d+)'), (m) => '${m[1]}.${m[2]}');
  }

  if (s.replaceAll(_token, '').trim().isNotEmpty) return null;
  final tokens = [for (final m in _token.allMatches(s)) m[0]!];
  final split = _split(tokens);
  if (split == null) return null;
  final first = _Angle.parse(tokens.sublist(0, split));
  final second = _Angle.parse(tokens.sublist(split));
  if (first == null || second == null) return null;

  final numbers = tokens.where(_isNumber).toList();
  final marked = tokens.any((t) => t == '°' || _isLetter(t));
  if (!marked && numbers.length < 6 && !numbers.any((n) => n.contains('.'))) {
    return null;
  }

  final (lat, lon) = first.isLongitude ? (second, first) : (first, second);
  if (lat.isLongitude || (lon.letter != null && !lon.isLongitude)) return null;
  if (lat.degrees.abs() > 90 || lon.degrees.abs() > 180) return null;
  return LatLng(lat.degrees, lon.degrees);
}

final _token = RegExp(r'''[+-]?\d+(?:\.\d+)?|[NSEW]|[°'",]''');

bool _isLetter(String t) => 'NSEW'.contains(t);
bool _isNumber(String t) => !_isLetter(t) && !'°\'",'.contains(t);

/// Index of the token that starts the second coordinate.
int? _split(List<String> tokens) {
  List<int> where(bool Function(String) test) => [
    for (final (i, t) in tokens.indexed)
      if (test(t)) i,
  ];

  final letters = where(_isLetter);
  if (letters.isNotEmpty) {
    if (letters.length != 2) return null;
    return letters.first == 0 ? letters[1] : letters.first + 1;
  }
  final commas = where((t) => t == ',');
  if (commas.isNotEmpty) return commas.length == 1 ? commas.first : null;
  final degrees = where((t) => t == '°');
  if (degrees.length == 2) return degrees[1] - 1;
  final numbers = where(_isNumber);
  return numbers.isNotEmpty && numbers.length.isEven
      ? numbers[numbers.length ~/ 2]
      : null;
}

class _Angle {
  const _Angle(this.degrees, this.letter);

  final double degrees;
  final String? letter;

  bool get isLongitude => letter == 'E' || letter == 'W';

  /// One to three numbers (degrees, minutes, seconds); only the last may
  /// have decimals.
  static _Angle? parse(List<String> tokens) {
    final letter = tokens.where(_isLetter).firstOrNull;
    final numbers = tokens.where(_isNumber).toList();
    if (numbers.isEmpty || numbers.length > 3) return null;
    if (numbers.take(numbers.length - 1).any((n) => n.contains('.'))) {
      return null;
    }
    final signed = numbers.first.startsWith(RegExp('[+-]'));
    if (signed && letter != null) return null;
    var degrees = double.parse(numbers.first).abs();
    for (final (i, n) in numbers.skip(1).indexed) {
      final value = double.parse(n);
      if (n.startsWith(RegExp('[+-]')) || value >= 60) return null;
      degrees += value / (i == 0 ? 60 : 3600);
    }
    final negative =
        numbers.first.startsWith('-') || letter == 'S' || letter == 'W';
    return _Angle(negative ? -degrees : degrees, letter);
  }
}
