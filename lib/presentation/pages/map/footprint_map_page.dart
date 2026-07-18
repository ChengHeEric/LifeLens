import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../providers/photo_provider.dart';
import '../../../data/models/photo_model.dart';
import '../../../core/utils/location_utils.dart';

class FootprintMapPage extends ConsumerStatefulWidget {
  const FootprintMapPage({super.key});

  @override
  ConsumerState<FootprintMapPage> createState() => _FootprintMapPageState();
}

class _FootprintMapPageState extends ConsumerState<FootprintMapPage> {
  final _mapController = MapController();
  double _sliderValue = 0;
  bool _showAll = true;
  LatLng? _lastCenter;

  void _updateCenter(List<PhotoModel> photos) {
    if (photos.isEmpty) return;
    final lat = photos.map((p) => p.latitude!).reduce((a, b) => a + b) / photos.length;
    final lng = photos.map((p) => p.longitude!).reduce((a, b) => a + b) / photos.length;
    final c = LatLng(lat, lng);
    if (_lastCenter == null || _lastCenter!.latitude != c.latitude || _lastCenter!.longitude != c.longitude) {
      _lastCenter = c;
      WidgetsBinding.instance.addPostFrameCallback((_) => _mapController.move(c, _mapController.camera.zoom));
    }
  }

  @override
  Widget build(BuildContext context) {
    final photosAsync = ref.watch(photosProvider);
    final photos = photosAsync.valueOrNull ?? [];
    final located = photos.where((p) => p.latitude != null && p.longitude != null).toList();
    final dates = located.map((p) => p.dateTaken).toList()..sort();
    final first = dates.isNotEmpty ? dates.first : DateTime.now();
    final last = dates.isNotEmpty ? dates.last : DateTime.now();
    final totalMonths = (last.year - first.year) * 12 + last.month - first.month;
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    String monthLabel(int m) {
      final abs = first.year * 12 + first.month - 1 + m;
      return '${months[(abs % 12 + 1) - 1]} ${abs ~/ 12}';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_showAll ? 'Footprint Map' : monthLabel(_sliderValue.round())),
        centerTitle: true,
      ),
      body: photosAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (photos) {
          final located = photos.where((p) => p.latitude != null && p.longitude != null).toList();
          if (located.isEmpty) {
            return const Center(child: Text('No photos with location data'));
          }

          final dates = located.map((p) => p.dateTaken).toList()..sort();
          final first = dates.first;
          final last = dates.last;
          final totalMonths = (last.year - first.year) * 12 + last.month - first.month;

          final offset = _sliderValue.round();
          final absMonth = first.year * 12 + first.month - 1 + offset;
          final targetYear = absMonth ~/ 12;
          final targetMonth = absMonth % 12 + 1;
          final filtered = _showAll
              ? located
              : located.where((p) =>
                  p.dateTaken.year == targetYear && p.dateTaken.month == targetMonth).toList();

          _updateCenter(filtered);

          final centerLat = filtered.isEmpty ? 0.0 : filtered.map((p) => p.latitude!).reduce((a, b) => a + b) / filtered.length;
          final centerLng = filtered.isEmpty ? 0.0 : filtered.map((p) => p.longitude!).reduce((a, b) => a + b) / filtered.length;

          return Column(
            children: [
              Expanded(
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: LatLng(centerLat, centerLng),
                    initialZoom: 3,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.lifelens.lifelens',
                    ),
                    MarkerLayer(
                      markers: _clusterMarkers(filtered).map((c) => Marker(
                        point: LatLng(c.lat, c.lng),
                        width: 36,
                        height: 36,
                        child: GestureDetector(
                          onTap: () {
                            _mapController.move(LatLng(c.lat, c.lng), 12);
                            _showPhotoSheet(c.photos);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.8),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: Center(
                              child: Text(
                                '${c.photos.length}',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                      )).toList(),
                    ),
                  ],
                ),
              ),
              _buildTimeSlider(totalMonths, first, last),
            ],
          );
        },
      ),
    );
  }

  // ponytail: O(n²) clustering, fine for <500 photos. Use grid hashing if performance matters.
  List<_Cluster> _clusterMarkers(List<PhotoModel> photos) {
    final clusters = <_Cluster>[];
    for (final p in photos) {
      bool merged = false;
      for (final c in clusters) {
        final dist = _distance(c.lat, c.lng, p.latitude!, p.longitude!);
        if (dist < 0.05) {
          c.lat = (c.lat * c.photos.length + p.latitude!) / (c.photos.length + 1);
          c.lng = (c.lng * c.photos.length + p.longitude!) / (c.photos.length + 1);
          c.photos.add(p);
          merged = true;
          break;
        }
      }
      if (!merged) {
        clusters.add(_Cluster(p.latitude!, p.longitude!, [p]));
      }
    }
    return clusters;
  }

  double _distance(double lat1, double lng1, double lat2, double lng2) {
    final dlat = (lat1 - lat2) * 111.32;
    final mid = (lat1 + lat2) / 2 * pi / 180;
    final dlng = (lng1 - lng2) * 111.32 * cos(mid);
    return sqrt(dlat * dlat + dlng * dlng);
  }

  void _showPhotoSheet(List<PhotoModel> photos) {
    final rows = (photos.length / 3).ceil();
    final h = rows * 110.0 + 24;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => SizedBox(
        height: h.clamp(100, 500),
        child: GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
          ),
          itemCount: photos.length,
          itemBuilder: (_, i) {
            final p = photos[i];
            return GestureDetector(
              onTap: () => _showPhotoDetail(p),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.file(
                  File(p.localPath),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.broken_image),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showPhotoDetail(PhotoModel photo) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Image.file(File(photo.localPath), fit: BoxFit.contain),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                '${photo.dateTaken.toString().substring(0, 10)}  '
                '${photo.latitude != null ? locationLabel(photo.latitude!, photo.longitude!) : ''}',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSlider(int totalMonths, DateTime first, DateTime last) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    String label(int m) {
      final abs = first.year * 12 + first.month - 1 + m;
      final y = abs ~/ 12;
      final mo = abs % 12 + 1;
      return '${months[mo - 1]} $y';
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Text('All'),
              Expanded(
                child: Slider(
                  min: 0,
                  max: totalMonths.toDouble(),
                  divisions: _showAll ? null : totalMonths,
                  value: _sliderValue,
                  label: _showAll ? 'All' : label(_sliderValue.round()),
                  onChanged: (v) {
                    setState(() {
                      _showAll = false;
                      _sliderValue = v;
                    });
                  },
                ),
              ),
              Text(label(totalMonths)),
            ],
          ),
          Text(
            _showAll ? 'All Time' : '',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Cluster {
  double lat;
  double lng;
  final List<PhotoModel> photos;
  _Cluster(this.lat, this.lng, this.photos);
}
