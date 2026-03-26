import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sqflite/sqflite.dart';
import 'package:hive/hive.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class MapScreen extends StatefulWidget {
  @override
  _MapScreenState createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  List<LatLng> markers = [];

  @override
  void initState() {
    super.initState();
    loadSOSMarkers();
  }

  // 🔥 LOAD SOS FROM DATABASE
  Future<void> loadSOSMarkers() async {
    List<LatLng> temp = [];

    try {
      if (kIsWeb) {
        var box = Hive.box('aidr_box');

        for (var item in box.values) {
          temp.add(LatLng(item['latitude'], item['longitude']));
        }
      } else {
        Database db = await openDatabase('aidr.db');

        List<Map<String, dynamic>> data = await db.query('reports');

        for (var item in data) {
          temp.add(LatLng(item['latitude'], item['longitude']));
        }
      }

      setState(() {
        markers = temp;
      });
    } catch (e) {
      print("Error loading markers: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Disaster Map"),
        backgroundColor: Colors.red,
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(12.9716, 77.5946), // Bangalore
          initialZoom: 13,
        ),
        children: [
          TileLayer(
            urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
            userAgentPackageName: "com.example.aidr_net",
          ),

          // 🔥 DYNAMIC MARKERS
          MarkerLayer(
            markers: markers.map((point) {
              return Marker(
                point: point,
                width: 50,
                height: 50,
                child: Icon(
                  Icons.warning,
                  color: Colors.red,
                  size: 35,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}