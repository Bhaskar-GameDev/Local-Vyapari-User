import 'package:collection/collection.dart';
import 'package:firebase_database/firebase_database.dart';

Map<Object?, Object?> snapshotMap(DataSnapshot snapshot) {
  final value = snapshot.value;
  if (value is Map<Object?, Object?>) {
    return value;
  }

  if (value is Map) {
    return value.map((key, dynamic value) => MapEntry(key, value));
  }

  return const <Object?, Object?>{};
}

List<String> childKeysByScore(Map<Object?, Object?> map) {
  final entries = map.entries
      .map(
        (entry) => (
          id: entry.key.toString(),
          score: _scoreFromValue(entry.value),
        ),
      )
      .sorted((left, right) => right.score.compareTo(left.score));

  return entries.map((entry) => entry.id).toList(growable: false);
}

List<String> childKeys(Map<Object?, Object?> map) {
  return map.keys.map((key) => key.toString()).toList(growable: false);
}

int _scoreFromValue(Object? value) {
  if (value is num) {
    return value.toInt();
  }

  if (value is Map && value['score'] is num) {
    return (value['score'] as num).toInt();
  }

  return 0;
}

