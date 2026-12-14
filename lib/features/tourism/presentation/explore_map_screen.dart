import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/location_helper.dart';

class ExploreMapScreen extends StatefulWidget {
  const ExploreMapScreen({super.key});
  @override
  State<ExploreMapScreen> createState() => _ExploreMapScreenState();
}

class _ExploreMapScreenState extends State<ExploreMapScreen> {
  final MapController _mapController = MapController();
  LatLng _center = const LatLng(-6.7924, 39.2083); // Dar es Salaam default
  final List<Marker> _markers = [];
  bool _loadingLocation = true;

  @override
  void initState() {
    super.initState();
    _detectLocation();
  }

  Future<void> _detectLocation() async {
    try {
      final result = await LocationHelper.getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _center = LatLng(result.latitude, result.longitude);
        _loadingLocation = false;
        _addMarkers();
      });
      _mapController.move(_center, 12.0);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingLocation = false);
      _addMarkers();
    }
  }

  void _addMarkers() {
    final samples = [
      ('Serengeti National Park', -2.3333, 34.8333),
      ('Ngorongoro Crater', -3.1667, 35.5833),
      ('Zanzibar Stone Town', -6.1659, 39.2026),
      ('Mount Kilimanjaro', -3.0674, 37.3556),
    ];
    _markers.clear();
    for (final s in samples) {
      _markers.add(
        Marker(
          point: LatLng(s.$2, s.$3),
          width: 40,
          height: 40,
          child: GestureDetector(
            onTap: () => context.push('/explore'),
            child: const Icon(
              Icons.location_pin,
              color: AppColors.green,
              size: 40,
            ),
          ),
        ),
      );
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Map'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        elevation: 0,
      ),
      body: _loadingLocation
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _center,
                    initialZoom: 10,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.afcon.pamoja',
                      maxZoom: 19,
                    ),
                    MarkerLayer(markers: _markers),
                  ],
                ),
                Positioned(
                  bottom: 24,
                  right: 16,
                  child: FloatingActionButton.extended(
                    onPressed: _detectLocation,
                    backgroundColor: AppColors.green,
                    icon: const Icon(Icons.my_location, color: Colors.white),
                    label: const Text('Near Me',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
    );
  }
}