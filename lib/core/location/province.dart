import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import 'regions.dart';

const allProvinces = 'Semua provinsi';

final _names = {
  for (final name in provinces) name.toLowerCase(): name,
  'jakarta': 'DKI Jakarta',
  'daerah khusus ibukota jakarta': 'DKI Jakarta',
  'daerah khusus jakarta': 'DKI Jakarta',
  'di yogyakarta': 'Daerah Istimewa Yogyakarta',
  'diy': 'Daerah Istimewa Yogyakarta',
  'jogja': 'Daerah Istimewa Yogyakarta',
  'jabar': 'Jawa Barat',
  'jateng': 'Jawa Tengah',
  'jatim': 'Jawa Timur',
  'ntb': 'Nusa Tenggara Barat',
  'ntt': 'Nusa Tenggara Timur',
};

String? provinceOf(String location) {
  final parts = location
      .toLowerCase()
      .split(',')
      .reversed
      .map((s) => s.trim().replaceFirst(RegExp(r'^provinsi +'), ''));
  for (final part in parts) {
    final province = _names[part];
    if (province != null) return province;
  }
  for (final part in parts) {
    final province =
        regencies[part] ??
        regencies[part.replaceFirst(
          RegExp(r'^(kota|kabupaten|kab[.]?) +(administrasi +)?'),
          '',
        )];
    if (province != null) return province;
  }
  return null;
}

bool _inside(List ring, double x, double y) {
  var inside = false;
  for (int i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    final a = ring[i] as List, b = ring[j] as List;
    final ax = a[0] as num,
        ay = a[1] as num,
        bx = b[0] as num,
        by = b[1] as num;
    if ((ay > y) != (by > y) && x < (bx - ax) * (y - ay) / (by - ay) + ax) {
      inside = !inside;
    }
  }
  return inside;
}

// GeoJSON stores longitude before latitude. Interior rings exclude holes.
Future<String?> provinceAt(double latitude, double longitude) async {
  final map = jsonDecode(
    await rootBundle.loadString('assets/provinces.geojson'),
  ) as Map;
  for (final feature in map['features'] as List) {
    final geometry = feature['geometry'];
    final coords = geometry['coordinates'] as List;
    final polygons = geometry['type'] == 'Polygon' ? [coords] : coords;
    for (final polygon in polygons.cast<List>()) {
      if (_inside(polygon.first, longitude, latitude) &&
          !polygon.skip(1).any((ring) => _inside(ring, longitude, latitude))) {
        return provinceOf(feature['properties']['PROVINSI'] as String);
      }
    }
  }
  return null;
}

Future<String?> detectProvince() async {
  if (!kIsWeb) {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw PermissionDeniedException('Location permission denied');
    }
  }
  final position = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.low,
      timeLimit: Duration(seconds: 12),
    ),
  );
  return provinceAt(position.latitude, position.longitude);
}
