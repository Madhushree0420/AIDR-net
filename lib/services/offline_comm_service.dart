// lib/services/offline_comm_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:nearby_connections/nearby_connections.dart';
import 'package:geolocator/geolocator.dart';

class OfflineCommService {
  static const Strategy STRATEGY = Strategy.P2P_STAR;

  final String userName;
  final Nearby nearby = Nearby();
  Function(Map<String, dynamic>)? onMessageReceived;

  OfflineCommService({required this.userName, this.onMessageReceived});

  Future<void> startAdvertisingAndDiscovery() async {
    if (kIsWeb) return; // Nearby Connections works only on mobile

    // Start advertising
    await nearby.startAdvertising(
      userName,
      strategy: STRATEGY,
      onConnectionInitiated: (id, info) => nearby.acceptConnection(id),
      onConnectionResult: (id, status) {
        print('Connection result: $status from $id');
      },
      onDisconnected: (id) => print('Disconnected from $id'),
    );

    // Start discovering
    await nearby.startDiscovery(
      userName,
      strategy: STRATEGY,
      onEndpointFound: (id, name, serviceId) async {
        print('Found endpoint: $name ($id)');
        await nearby.requestConnection(userName, id);
      },
      onEndpointLost: (id) => print('Lost endpoint: $id'),
    );

    // Listen for incoming messages
    nearby.payloadStream.listen((payload) {
      if (payload.type == PayloadType.BYTES && payload.bytes != null) {
        String message = utf8.decode(payload.bytes!);
        Map<String, dynamic> data = jsonDecode(message);
        if (onMessageReceived != null) onMessageReceived!(data);
      }
    });
  }

  Future<void> sendMessage(Map<String, dynamic> message) async {
    String jsonMessage = jsonEncode(message);
    nearby.sendPayload(
      nearby.getConnectedEndpoints(),
      Payload.bytes(utf8.encode(jsonMessage)),
    );
  }

  Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  void stop() {
    nearby.stopAllEndpoints();
  }
}