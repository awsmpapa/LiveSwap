import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

import 'city_video_screen.dart';

class MapExploreScreen extends StatefulWidget {
  const MapExploreScreen({super.key});

  @override
  State<MapExploreScreen> createState() => _MapExploreScreenState();
}

class _MapExploreScreenState extends State<MapExploreScreen> {
  late GoogleMapController mapController;
  final Map<MarkerId, Marker> _markers = {};

  final Map<String, LatLng> cityLocations = {
    'Seoul': const LatLng(37.5665, 126.9780),
    'New York': const LatLng(40.7128, -74.0060),
    'Tokyo': const LatLng(35.6895, 139.6917),
    'Paris': const LatLng(48.8566, 2.3522),
  };

  @override
  void initState() {
    super.initState();
    _loadCityVideoCounts();
  }

  Future<void> _loadCityVideoCounts() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('liveVideos')
        .where(
          'uploadedAt',
          isGreaterThan: Timestamp.fromDate(
            DateTime.now().subtract(const Duration(minutes: 30)),
          ),
        )
        .get();

    Map<String, int> cityCounts = {};

    for (var doc in snapshot.docs) {
      final city = doc['city'];
      if (cityLocations.containsKey(city)) {
        cityCounts[city] = (cityCounts[city] ?? 0) + 1;
      }
    }

    for (final entry in cityCounts.entries) {
      final city = entry.key;
      final count = entry.value;
      final position = cityLocations[city]!;

      final markerId = MarkerId(city);

      final hue = count >= 10 ? BitmapDescriptor.hueRed : count >= 5 ? BitmapDescriptor.hueOrange : BitmapDescriptor.hueGreen;

      final marker = Marker(
        markerId: markerId,
        position: position,
        icon: BitmapDescriptor.defaultMarkerWithHue(hue),
        infoWindow: InfoWindow(
          title: '$city',
          snippet: '지금 이 순간, $count개의 생생한 영상!',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CityVideoScreen(cityName: city)),
            );
          },
        ),
      );

      _markers[markerId] = marker;
    }

    setState(() {});
  }

  Future<void> _goToMyLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);

    mapController.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(position.latitude, position.longitude),
          zoom: 12,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('지금 이 순간, 어디를 탐험할까요?')),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(37.5665, 126.9780),
              zoom: 2.5,
            ),
            onMapCreated: (controller) {
              mapController = controller;
            },
            markers: Set<Marker>.of(_markers.values),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
          ),
          Positioned(
            bottom: 24,
            right: 16,
            child: FloatingActionButton(
              onPressed: _goToMyLocation,
              backgroundColor: Colors.deepPurple,
              child: const Icon(Icons.my_location),
            ),
          ),
        ],
      ),
    );
  }
}
