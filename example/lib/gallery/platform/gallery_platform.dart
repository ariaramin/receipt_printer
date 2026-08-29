/// User-initiated browser links; no backend, storage or telemetry.
library;

export 'gallery_platform_exception.dart';
export 'gallery_platform_stub.dart'
    if (dart.library.js_interop) 'gallery_platform_web.dart';
