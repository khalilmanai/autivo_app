import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:latlong2/latlong.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../app/theme/index.dart';

/// Interactive Tunisia map used both to pick a meeting point and to display a
/// listing's location. Tiles come from OpenStreetMap.
class MarketplaceMap extends StatelessWidget {
  const MarketplaceMap({
    required this.point,
    this.onPick,
    this.height = 220,
    this.zoom = 12,
    super.key,
  });

  final LatLng point;
  final ValueChanged<LatLng>? onPick;
  final double height;
  final double zoom;

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.of(context).colorScheme;
    final interactive = onPick != null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(
        height: height,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: point,
            initialZoom: zoom,
            minZoom: 6,
            maxZoom: 18,
            onTap: interactive
                ? (_, latLng) => onPick!.call(
                    LatLng(
                      latLng.latitude.clamp(30.0, 38.0),
                      latLng.longitude.clamp(7.0, 12.0),
                    ),
                  )
                : null,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.autivo.app',
              maxNativeZoom: 19,
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: point,
                  width: 40,
                  height: 40,
                  alignment: Alignment.bottomCenter,
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedLocation01,
                    size: 36,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
