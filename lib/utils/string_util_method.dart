String getInitials(String fullName) {
  final cleaned = fullName.trim();
  if (cleaned.isEmpty) return "U";

  final parts = cleaned
      .split(RegExp(r'[\s\-_]+'))
      .where((p) => p.trim().isNotEmpty)
      .toList();

  if (parts.isEmpty) return "U";
  if (parts.length >= 2) {
    return "${parts.first[0]}${parts.last[0]}".toUpperCase();
  }

  final single = parts.first;
  return single.length >= 2
      ? single.substring(0, 2).toUpperCase()
      : single[0].toUpperCase();
}
