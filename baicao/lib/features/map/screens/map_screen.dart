import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../../../data/models/book_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/book_repository.dart';
import '../widgets/book_map_pin.dart';
import '../widgets/map_book_carousel.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  BookModel? selected;
  LatLng? _userLocation;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    Position position = await Geolocator.getCurrentPosition();
    if (!mounted) return;

    setState(() {
      _userLocation = LatLng(position.latitude, position.longitude);
    });
    _mapController.move(_userLocation!, 14.0);
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.watch<BookRepository>();
    final currentUser = context.watch<AuthRepository>().currentUser;
    
    // Bỏ qua sách của chính mình
    var books = repository.books.where((b) => b.owner.id != currentUser?.id).toList();

    if (_userLocation != null) {
      const distance = Distance();
      books = books.where((book) {
        if (book.location == null) return false;
        final km = distance.as(LengthUnit.Kilometer, _userLocation!, book.location!);
        return km <= 50; // Mở rộng bán kính lên 50km
      }).toList();
    }

    if (books.isEmpty) {
      selected = null;
    } else if (selected == null || !books.any((book) => book.id == selected?.id)) {
      selected = books.first;
    }

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter:
                  _userLocation ??
                  const LatLng(10.762622, 106.660172), // Default to HCMC
              initialZoom: 14.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.baicao',
              ),
              MarkerLayer(
                markers: [
                  if (_userLocation != null)
                    Marker(
                      point: _userLocation!,
                      width: 24,
                      height: 24,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                        ),
                      ),
                    ),
                  ...books.where((b) => b.location != null).map((book) {
                    return Marker(
                      point: book.location!,
                      width: 60,
                      height: 60,
                      child: GestureDetector(
                        onTap: () => setState(() => selected = book),
                        child: BookMapPin(
                          book: book,
                          onTap: () => setState(() => selected = book),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const ListTile(
                  leading: Icon(Icons.search),
                  title: Text('Sách quanh vị trí của bạn'),
                ),
              ),
            ),
          ),
          if (selected != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: MapBookCarousel(book: selected!),
            ),
        ],
      ),
    );
  }
}
