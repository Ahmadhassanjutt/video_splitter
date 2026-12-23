/// Split ke baad bana hua ek part.
class VideoPart {
  const VideoPart({
    required this.index,
    required this.path,
    required this.name,
    required this.sizeBytes,
  });

  /// 1 se shuru hota hai (Part 01, Part 02, ...)
  final int index;
  final String path;
  final String name;
  final int sizeBytes;

  String get label => 'Part ${index.toString().padLeft(2, '0')}';
}
