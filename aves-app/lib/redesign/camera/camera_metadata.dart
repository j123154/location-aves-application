/// Camera metadata captured by the redesign's batch editor.
///
/// This is intentionally independent from the rest of Aves so it can also be
/// reused by a future iOS target.
class CameraMetadata {
  final String brand;
  final String model;
  final String lens;
  final String aperture;
  final String shutter;
  final String iso;
  final String focal;
  final bool writeXmp;
  final int savedAt;

  const CameraMetadata({
    required this.brand,
    required this.model,
    this.lens = '后置三摄',
    this.aperture = '',
    this.shutter = '',
    this.iso = '',
    this.focal = '',
    this.writeXmp = true,
    this.savedAt = 0,
  });

  String get summary => [aperture, shutter, iso, focal].where((v) => v.isNotEmpty).join(' · ');

  Map<String, dynamic> toJson() => {
        'brand': brand,
        'model': model,
        'lens': lens,
        'aperture': aperture,
        'shutter': shutter,
        'iso': iso,
        'focal': focal,
        'writeXmp': writeXmp,
        'savedAt': savedAt,
      };

  factory CameraMetadata.fromJson(Map<String, dynamic> json) {
    String read(String key) => (json[key] as String?)?.trim() ?? '';
    return CameraMetadata(
      brand: read('brand'),
      model: read('model'),
      lens: read('lens').isEmpty ? '后置三摄' : read('lens'),
      aperture: read('aperture'),
      shutter: read('shutter'),
      iso: read('iso'),
      focal: read('focal'),
      writeXmp: json['writeXmp'] as bool? ?? true,
      savedAt: (json['savedAt'] as num?)?.toInt() ?? 0,
    );
  }
}
