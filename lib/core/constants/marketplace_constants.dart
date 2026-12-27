import 'package:latlong2/latlong.dart';

/// Tunisia's 24 governorates with their capital coordinates.
/// Keep in sync with the backend `TUNISIAN_GOVERNORATES`.
class GovernorateInfo {
  const GovernorateInfo(this.name, this.latitude, this.longitude);

  final String name;
  final double latitude;
  final double longitude;

  LatLng get center => LatLng(latitude, longitude);
}

const List<GovernorateInfo> tunisianGovernorates = [
  GovernorateInfo('Tunis', 36.8065, 10.1815),
  GovernorateInfo('Ariana', 36.8547, 10.1978),
  GovernorateInfo('Ben Arous', 36.7333, 10.1208),
  GovernorateInfo('Manouba', 36.8111, 9.9333),
  GovernorateInfo('Nabeul', 36.4561, 10.7376),
  GovernorateInfo('Zaghouan', 36.4028, 10.1428),
  GovernorateInfo('Bizerte', 37.2744, 9.8739),
  GovernorateInfo('Béja', 36.7256, 9.1817),
  GovernorateInfo('Jendouba', 36.5011, 8.7794),
  GovernorateInfo('Le Kef', 36.1692, 8.7044),
  GovernorateInfo('Siliana', 36.0842, 9.3708),
  GovernorateInfo('Sousse', 35.8256, 10.6369),
  GovernorateInfo('Monastir', 35.7781, 10.8278),
  GovernorateInfo('Mahdia', 35.5047, 11.0622),
  GovernorateInfo('Sfax', 34.7406, 10.7603),
  GovernorateInfo('Kairouan', 35.6781, 10.0963),
  GovernorateInfo('Kasserine', 35.1675, 9.1394),
  GovernorateInfo('Sidi Bouzid', 35.0389, 9.4847),
  GovernorateInfo('Gabès', 33.8815, 10.0982),
  GovernorateInfo('Medenine', 33.3547, 10.5054),
  GovernorateInfo('Tataouine', 32.9304, 10.4488),
  GovernorateInfo('Gafsa', 34.425, 8.7842),
  GovernorateInfo('Tozeur', 33.9292, 8.1347),
  GovernorateInfo('Kébili', 33.7044, 8.9683),
];

GovernorateInfo? findGovernorate(String name) {
  for (final g in tunisianGovernorates) {
    if (g.name.toLowerCase() == name.trim().toLowerCase()) return g;
  }
  return null;
}

const LatLng tunisiaCenter = LatLng(35.4, 9.6);
