import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/material.dart' as m show Text;
import 'package:nutriverse/core/l10n.dart';
import 'package:nutriverse/core/theme_toggle.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key, this.initial});

  final LatLng? initial;

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  static const _cairo = LatLng(30.0444, 31.2357);
  final _map = MapController();
  late LatLng? _point = widget.initial;

  void _say(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _select(LatLng p) {
    if (!mounted) return;
    setState(() => _point = p);
    _map.move(p, 16);
  }

  Future<void> _myLocation() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        return _say('Location permission is off. Search or tap the map instead.');
      }
      final p = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(timeLimit: Duration(seconds: 15)));
      _select(LatLng(p.latitude, p.longitude));
    } catch (_) {
      _say('Could not get your location. Search or tap the map instead.');
    }
  }

  // Same Nominatim search as the reference project. Runs on submit only.
  Future<void> _search(String query) async {
    if (query.trim().isEmpty) return;
    try {
      final r = await http.get(
        Uri.https('nominatim.openstreetmap.org', '/search', {'format': 'json', 'limit': '1', 'q': query}),
        headers: {'User-Agent': 'NutriVerse/1.0', 'Accept-Language': 'en'},
      ).timeout(const Duration(seconds: 15));
      final list = jsonDecode(r.body) as List;
      if (list.isEmpty) return _say('Place not found.');
      _select(LatLng(double.parse(list[0]['lat']), double.parse(list[0]['lon'])));
    } catch (_) {
      _say('Search failed. Check your connection.');
    }
  }

  Future<void> _openGoogleMaps() async {
    final p = _point!;
    final url = Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': '${p.latitude},${p.longitude}'});
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) _say('Could not open Google Maps.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(actions: const [ThemeToggleButton()], title: const Text('Delivery location')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            textInputAction: TextInputAction.search,
            onSubmitted: _search,
            decoration: InputDecoration(
              hintText: 'Search area or street',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(tooltip: 'My location', onPressed: _myLocation, icon: const Icon(Icons.my_location)),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: widget.initial ?? _cairo,
              initialZoom: 13,
              onTap: (_, p) => setState(() => _point = p),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.flutter_project',
              ),
              if (_point != null)
                MarkerLayer(markers: [
                  Marker(
                    point: _point!,
                    width: 44,
                    height: 44,
                    alignment: Alignment.topCenter,
                    child: const Icon(Icons.location_pin, color: Colors.red, size: 44),
                  ),
                ]),
              const SimpleAttributionWidget(source: m.Text('OpenStreetMap contributors')),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                child: OutlinedButton(onPressed: _point == null ? null : _openGoogleMaps, child: const Text('Check in Google Maps')),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: _point == null ? null : () => Navigator.pop(context, _point),
                  child: const Text('Use this location'),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
