import 'package:aves/redesign/camera/camera_brands.dart';
import 'package:aves/redesign/camera/camera_metadata.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('camera brands include the requested phone brands', () {
    expect(cameraBrands, containsAll(['一加', '红米', '真我', '魅族']));
    expect(cameraBrands.length, 12);
  });

  test('camera metadata JSON round trip', () {
    const metadata = CameraMetadata(
      brand: '一加',
      model: 'OnePlus 13',
      lens: '后置三摄',
      aperture: 'f/1.6',
      shutter: '1/200 s',
      iso: 'ISO 100',
      focal: '23 mm',
      writeXmp: false,
      savedAt: 123,
    );

    final decoded = CameraMetadata.fromJson(metadata.toJson());

    expect(decoded.brand, '一加');
    expect(decoded.model, 'OnePlus 13');
    expect(decoded.lens, '后置三摄');
    expect(decoded.aperture, 'f/1.6');
    expect(decoded.shutter, '1/200 s');
    expect(decoded.iso, 'ISO 100');
    expect(decoded.focal, '23 mm');
    expect(decoded.writeXmp, isFalse);
    expect(decoded.savedAt, 123);
    expect(decoded.summary, 'f/1.6 · 1/200 s · ISO 100 · 23 mm');
  });
}
