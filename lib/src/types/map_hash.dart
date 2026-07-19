import 'package:flutter/foundation.dart';

/// Re-exported so config classes get content-based [mapEquals] and
/// [mapContentHash] from a single import.
export 'package:flutter/foundation.dart' show mapEquals;

/// Content-based hash for a map, kept consistent with [mapEquals].
///
/// Two maps with equal entries produce the same hash regardless of insertion
/// order or instance identity. Config classes that compare their `Map` fields
/// with `mapEquals` must hash them with this — otherwise equal objects could
/// have different hash codes, breaking the `==`/`hashCode` contract.
int mapContentHash<K, V>(Map<K, V>? map) {
  if (map == null) return 0;
  return Object.hashAllUnordered(
    map.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );
}
