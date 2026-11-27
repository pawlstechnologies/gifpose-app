import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:giftpose/screens/requester_flow/viewmodels/requester_viewmodel.dart';
import 'package:giftpose/utils/localization_provider.dart';
import 'package:giftpose/utils/theme/giftpose_text_style.dart';
import 'package:giftpose/utils/widgets/Giftpose_basescafold.dart';
import 'package:giftpose/utils/widgets/giftpose_button.dart';
import 'package:giftpose/utils/widgets/spacing.dart';

class EditLocationView extends StatefulWidget {
  final String? currentLocation;
  final Function(String location, String? postcode)? onLocationSelected;

  const EditLocationView({
    super.key,
    this.currentLocation,
    this.onLocationSelected,
  });

  @override
  State<EditLocationView> createState() => _EditLocationViewState();
}

class _EditLocationViewState extends State<EditLocationView> {
  final TextEditingController _postcodeCtrl = TextEditingController();
  late String _selectedLocationName;
  String? _resolvedPostcode;
  LatLng _currentCoordinates = const LatLng(51.5072, -0.1276); // London default
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    final vm = context.read<RequesterViewModel>();
    _selectedLocationName = (widget.currentLocation != null &&
            widget.currentLocation!.trim().isNotEmpty)
        ? widget.currentLocation!.trim()
        : vm.pickupLocation;
    _resolvedPostcode =
        vm.pickupPostcode.isNotEmpty ? vm.pickupPostcode : _selectedLocationName;
    _postcodeCtrl.text = _selectedLocationName;

    if (vm.pickupLat != null &&
        vm.pickupLng != null &&
        (vm.pickupLat != 0 || vm.pickupLng != 0)) {
      _currentCoordinates = LatLng(vm.pickupLat!, vm.pickupLng!);
    } else {
      // Geocode current location string asynchronously if no coordinates yet
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _geocodeQuery(_selectedLocationName, updateTextField: false);
      });
    }

    _updateMarker();
  }

  void _updateMarker() {
    _markers
      ..clear()
      ..add(
        Marker(
          markerId: const MarkerId('selected_location'),
          position: _currentCoordinates,
          infoWindow: InfoWindow(title: _selectedLocationName),
        ),
      );
  }

  Future<void> _geocodeQuery(
    String query, {
    bool updateTextField = true,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    setState(() {
      _isSearching = true;
      _selectedLocationName = trimmed;
      _resolvedPostcode = trimmed;
    });

    try {
      final locations = await locationFromAddress(trimmed);
      if (locations.isNotEmpty && mounted) {
        final loc = locations.first;
        final newLatLng = LatLng(loc.latitude, loc.longitude);

        String displayLabel = trimmed;
        String? postCode = trimmed;
        try {
          final placemarks = await placemarkFromCoordinates(
            loc.latitude,
            loc.longitude,
          );
          if (placemarks.isNotEmpty) {
            final p = placemarks.first;
            final city = (p.locality?.isNotEmpty == true
                    ? p.locality
                    : p.subAdministrativeArea) ??
                '';
            final pc = p.postalCode ?? '';
            if (city.isNotEmpty && pc.isNotEmpty) {
              displayLabel = "$city, $pc";
              postCode = pc;
            } else if (city.isNotEmpty) {
              displayLabel = city;
            } else if (pc.isNotEmpty) {
              displayLabel = pc;
              postCode = pc;
            }
          }
        } catch (_) {}

        if (mounted) {
          setState(() {
            _currentCoordinates = newLatLng;
            _selectedLocationName = displayLabel;
            _resolvedPostcode = postCode;
            if (updateTextField) {
              _postcodeCtrl.text = displayLabel;
            }
            _updateMarker();
          });
          _mapController?.animateCamera(
            CameraUpdate.newLatLngZoom(newLatLng, 13),
          );
        }
      }
    } catch (_) {
      // Keep user's typed location string even if geocoding service fails
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  Future<void> _onMapTapped(LatLng position) async {
    setState(() {
      _currentCoordinates = position;
      _updateMarker();
    });

    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty && mounted) {
        final p = placemarks.first;
        final city = (p.locality?.isNotEmpty == true
                ? p.locality
                : p.subAdministrativeArea) ??
            '';
        final pc = p.postalCode ?? '';
        final label = (city.isNotEmpty && pc.isNotEmpty)
            ? "$city, $pc"
            : (city.isNotEmpty
                ? city
                : (pc.isNotEmpty ? pc : _selectedLocationName));
        setState(() {
          _selectedLocationName = label;
          _resolvedPostcode = pc.isNotEmpty ? pc : label;
          _postcodeCtrl.text = label;
          _updateMarker();
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _postcodeCtrl.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final hintColor =
        isDark ? const Color(0xFFA1A2AE) : const Color(0xFF9CA3AF);
    final surfaceColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB);

    return GiftPoseBaseScaffold(
      includeHorizontalPadding: true,
      includeVerticalPadding: false,
      showAppBar: false,
      builder: (size) {
        return SafeArea(
          child: Column(
            children: [
              const YMargin(16),
              // App Bar
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.pop(context);
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.centerLeft,
                      child: Icon(
                        Icons.chevron_left,
                        size: 28,
                        color: textColor,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      "Edit Location".tr(context),
                      textAlign: TextAlign.center,
                      style: GiftPoseTextStyle.normal(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
              const YMargin(16),

              // Search Bar
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: borderColor,
                    width: 1,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      size: 20,
                      color: hintColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _postcodeCtrl,
                        textInputAction: TextInputAction.search,
                        style: GiftPoseTextStyle.normal(
                          fontSize: 14,
                          color: textColor,
                        ),
                        onChanged: (val) {
                          if (val.trim().isNotEmpty) {
                            setState(() {
                              _selectedLocationName = val.trim();
                            });
                          }
                        },
                        onSubmitted: (val) {
                          if (val.trim().isNotEmpty) {
                            _geocodeQuery(val.trim());
                          }
                        },
                        decoration: InputDecoration(
                          hintText:
                              "Enter your postcode or city".tr(context),
                          hintStyle: GiftPoseTextStyle.normal(
                            fontSize: 14,
                            color: hintColor,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (_isSearching)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF24B550),
                          ),
                        ),
                      )
                    else if (_postcodeCtrl.text.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _geocodeQuery(_postcodeCtrl.text);
                        },
                        child: const Icon(
                          Icons.arrow_forward,
                          size: 18,
                          color: Color(0xFF24B550),
                        ),
                      ),
                  ],
                ),
              ),
              const YMargin(16),

              // Google Map View
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: _currentCoordinates,
                          zoom: 12,
                        ),
                        markers: _markers,
                        onMapCreated: (controller) {
                          _mapController = controller;
                        },
                        onTap: _onMapTapped,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                      ),
                      // Centered Location Label Pill
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E1E1E).withOpacity(0.92)
                                : Colors.white.withOpacity(0.92),
                            borderRadius: BorderRadius.circular(20),
                            border: isDark
                                ? Border.all(
                                    color: const Color(0xFF2A2A2A),
                                    width: 1,
                                  )
                                : null,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.12),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 16,
                                color: Color(0xFF24B550),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  _selectedLocationName,
                                  style: GiftPoseTextStyle.normal(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: textColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const YMargin(20),

              // Submit Button
              GiftPoseButton(
                title: "Submit".tr(context),
                onTap: () async {
                  HapticFeedback.heavyImpact();
                  final typed = _postcodeCtrl.text.trim();
                  if (typed.isNotEmpty && typed != _selectedLocationName) {
                    await _geocodeQuery(typed, updateTextField: true);
                  }
                  if (!context.mounted) return;

                  final loc = _selectedLocationName.trim().isNotEmpty
                      ? _selectedLocationName.trim()
                      : (typed.isNotEmpty ? typed : "United Kingdom");
                  final pc = _resolvedPostcode ?? loc;

                  if (widget.onLocationSelected != null) {
                    widget.onLocationSelected!(loc, pc);
                  } else {
                    final vm = context.read<RequesterViewModel>();
                    vm.setLocation(
                      loc,
                      postcode: pc,
                      lat: _currentCoordinates.latitude,
                      lng: _currentCoordinates.longitude,
                    );
                  }
                  Navigator.pop(context, loc);
                },
              ),
              const YMargin(16),
            ],
          ),
        );
      },
    );
  }
}
