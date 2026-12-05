import 'dart:convert';

/// Produces deterministic JSON by recursively sorting object keys
/// lexicographically and serializing without insignificant whitespace.
String canonicalJsonEncode(Object? value) {
  return jsonEncode(_normalize(value));
}

Object? _normalize(Object? value) {
  if (value is Map) {
    final sorted = <String, Object?>{};
    final keys = value.keys.map((k) => k.toString()).toList()..sort();
    for (final key in keys) {
      sorted[key] = _normalize(value[key]);
    }
    return sorted;
  }
  if (value is List) {
    return value.map(_normalize).toList();
  }
  return value;
}
