String fmt(double n) {
  if (n == 0) return '0';
  final parts = n.toStringAsPrecision(12).split('e');
  if (parts.first.contains('.')) {
    parts[0] = parts.first.replaceFirst(RegExp(r'\.?0+$'), '');
  }
  return parts.join('e');
}
