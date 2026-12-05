import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';

class PetaWarga extends StatefulWidget {
  const PetaWarga({super.key});

  @override
  State<PetaWarga> createState() => _PetaWargaState();
}

class _PetaWargaState extends State<PetaWarga> {
  GoogleMapController? _mapController;
  LatLng _selectedLocation = const LatLng(-7.9519, 112.6075); // Fallback default
  bool _isSavedInDb = false;
  bool _isLoading = true;
  bool _isSaving = false;
  final TextEditingController _patokanController = TextEditingController();

  FirebaseDatabase get _database => FirebaseDatabase.instanceFor(
        app: Firebase.app(),
        databaseURL: 'https://smart-trash-node-default-rtdb.asia-southeast1.firebasedatabase.app',
      );

  @override
  void initState() {
    super.initState();
    _loadInitialLocation();
  }

  @override
  void dispose() {
    _patokanController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialLocation() async {
    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;
      final snapshot = await _database.ref('users/$uid').get();

      if (snapshot.exists && snapshot.value != null) {
        Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
        double? latRumah = (data['lat_rumah'] as num?)?.toDouble();
        double? lngRumah = (data['lng_rumah'] as num?)?.toDouble();

        if (latRumah != null && lngRumah != null) {
          if (mounted) {
            setState(() {
              _selectedLocation = LatLng(latRumah, lngRumah);
              _patokanController.text = (data['patokan_rumah'] ?? '').toString();
              _isSavedInDb = true;
              _isLoading = false;
            });
          }
          return;
        }
      }

      // Jika belum pernah simpan lokasi rumah, coba ambil posisi GPS saat ini sebagai titik awal
      await _ambilGpsSaatIni(silent: true);
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _ambilGpsSaatIni({bool silent = false}) async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!silent && mounted) {
          _showSnackBar('Nyalakan GPS HP untuk mengambil posisi saat ini.', const Color(0xFFF59E0B));
        }
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) setState(() => _isLoading = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      LatLng posisiBaru = LatLng(position.latitude, position.longitude);
      if (mounted) {
        setState(() {
          _selectedLocation = posisiBaru;
          _isLoading = false;
        });
      }

      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: posisiBaru, zoom: 17.5),
        ),
      );
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _simpanLokasiRumah() async {
    setState(() => _isSaving = true);
    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;
      await _database.ref('users/$uid').update({
        'lat_rumah': _selectedLocation.latitude,
        'lng_rumah': _selectedLocation.longitude,
        'patokan_rumah': _patokanController.text.trim(),
      });

      if (mounted) {
        setState(() {
          _isSavedInDb = true;
          _isSaving = false;
        });
        FocusScope.of(context).unfocus();
        _showSnackBar('Lokasi rumah berhasil dikunci!', const Color(0xFF059669));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        _showSnackBar('Gagal menyimpan lokasi rumah.', const Color(0xFFEF4444));
      }
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Atur Lokasi Rumah',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF059669)))
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _selectedLocation,
                    zoom: 17.0,
                  ),
                  onMapCreated: (controller) => _mapController = controller,
                  onTap: (LatLng posisiTap) {
                    setState(() => _selectedLocation = posisiTap);
                  },
                  markers: {
                    Marker(
                      markerId: const MarkerId('lokasi_rumah'),
                      position: _selectedLocation,
                      draggable: true,
                      onDragEnd: (LatLng posisiGeser) {
                        setState(() => _selectedLocation = posisiGeser);
                      },
                      infoWindow: const InfoWindow(
                        title: 'Titik Lokasi Rumah',
                        snippet: 'Ketuk peta atau geser pin ini',
                      ),
                      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
                    ),
                  },
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                ),

                // Badge status di bagian atas peta
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isSavedInDb ? Icons.home_rounded : Icons.warning_amber_rounded,
                          color: _isSavedInDb ? const Color(0xFF059669) : const Color(0xFFF59E0B),
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _isSavedInDb
                                ? 'Titik rumah tersimpan. Ketuk peta jika ingin memindahkan pin.'
                                : 'Lokasi rumah belum disimpan. Ketuk peta tepat di lokasi rumah Anda.',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Tombol arahkan ke posisi GPS HP saat ini (jika warga sedang di rumah)
                Positioned(
                  bottom: 215,
                  right: 16,
                  child: FloatingActionButton.small(
                    heroTag: 'btn_gps_rumah',
                    backgroundColor: Colors.white,
                    onPressed: () => _ambilGpsSaatIni(silent: false),
                    child: const Icon(Icons.my_location_rounded, color: Color(0xFF059669)),
                  ),
                ),

                // Panel bawah untuk input patokan & tombol simpan
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 6)),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Koordinat: ${_selectedLocation.latitude.toStringAsFixed(6)}, ${_selectedLocation.longitude.toStringAsFixed(6)}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _patokanController,
                          style: const TextStyle(fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Patokan rumah (opsional, misal: Pagar hitam)',
                            prefixIcon: const Icon(Icons.edit_location_alt_outlined, color: Color(0xFF059669), size: 20),
                            filled: true,
                            fillColor: const Color(0xFFF8FAFC),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isSaving ? null : _simpanLokasiRumah,
                            icon: _isSaving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : const Icon(Icons.save_rounded, size: 20),
                            label: Text(
                              _isSaving ? 'Menyimpan...' : 'Simpan Lokasi Rumah',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}