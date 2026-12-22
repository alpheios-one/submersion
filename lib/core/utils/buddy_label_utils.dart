/// Small label helpers for buddy lists.
library;

/// Returns the initials of a buddy name, e.g. "Ana Lopez" -> "AL".
String buddyInitials(String name) {
  final parts = name.split(' ');
  return parts.map((part) => part[0]).join().toUpperCase();
}

/// Returns the tag used most often in [tags].
String mostFrequentTag(List<String> tags) {
  final counts = <String, int>{};
  for (final tag in tags) {
    counts[tag] = (counts[tag] ?? 0) + 1;
  }
  final sorted = counts.entries.toList()
    ..sort((a, b) => a.value.compareTo(b.value));
  return sorted.first.key;
}
