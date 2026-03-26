import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'screens/report_screen.dart';
import 'screens/map_screen.dart';

// Nearby
import 'package:nearby_connections/nearby_connections.dart';
import 'dart:typed_data';
import 'dart:convert';

// Database
import 'dart:io' show Platform;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';

// Web DB
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Location + Connectivity
import 'package:geolocator/geolocator.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

// Background Sync
import 'package:workmanager/workmanager.dart';

void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    await syncPendingSOS();
    return Future.value(true);
  });
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Workmanager().initialize(callbackDispatcher, isInDebugMode: true);

  await Workmanager().registerPeriodicTask(
    "syncTask",
    "syncSOS",
    frequency: Duration(minutes: 15),
  );

  if (kIsWeb) {
    await Hive.initFlutter();
    await Hive.openBox('aidr_box');
  } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(AIDRNet());
}

class AIDRNet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AIDR-Net',
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Strategy strategy = Strategy.P2P_CLUSTER;

  @override
  void initState() {
    super.initState();
    startDiscovery();
  }

  // ------------------ SOS ------------------
  Future<void> handleSOS(BuildContext context) async {
    try {
      Position position = await getLocation();

      Map<String, dynamic> sos = {
        'type': 'SOS',
        'description': 'Emergency! Help needed',
        'latitude': position.latitude,
        'longitude': position.longitude,
        'timestamp': DateTime.now().toIso8601String(),
        'synced': 0,
      };

      if (kIsWeb) {
        var box = Hive.box('aidr_box');
        await box.add(sos);
      } else {
        Database db = await openDatabase(
          'aidr.db',
          version: 1,
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE IF NOT EXISTS reports(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                type TEXT,
                description TEXT,
                latitude REAL,
                longitude REAL,
                timestamp TEXT,
                synced INTEGER
              )
            ''');
          },
        );

        await db.insert('reports', sos);
      }

      await startAdvertisingAndSendSOS(position);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("🚨 SOS Sent + Shared Nearby")),
      );
    } catch (e) {
      print(e);
    }
  }

  // ------------------ LOCATION ------------------
  Future<Position> getLocation() async {
    bool enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) throw "Location disabled";

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return await Geolocator.getCurrentPosition();
  }

  // ------------------ SEND SOS ------------------
  Future<void> startAdvertisingAndSendSOS(Position position) async {
    try {
      await Nearby().startAdvertising(
        "SOS_Device",
        strategy,
        onConnectionInitiated: (id, info) {
          Nearby().acceptConnection(
            id,
            onPayLoadRecieved: (id, payload) {},
            onPayloadTransferUpdate: (id, update) {},
          );
        },
        onConnectionResult: (id, status) async {
          if (status == Status.CONNECTED) {
            String message = jsonEncode({
              "type": "SOS",
              "lat": position.latitude,
              "lng": position.longitude,
              "msg": "Emergency!"
            });

            await Nearby().sendBytesPayload(
              id,
              Uint8List.fromList(utf8.encode(message)),
            );
          }
        },
        onDisconnected: (id) {},
      );
    } catch (e) {
      print("Nearby Send Error: $e");
    }
  }

  // ------------------ RECEIVE SOS ------------------
  Future<void> startDiscovery() async {
    try {
      await Nearby().startDiscovery(
        "SOS_Device",
        strategy,
        onEndpointFound: (id, name, serviceId) {
          Nearby().requestConnection(
            "Receiver",
            id,
            onConnectionInitiated: (id, info) {
              Nearby().acceptConnection(
                id,
                onPayLoadRecieved: (id, payload) {
                  if (payload.type == PayloadType.BYTES) {
                    String data = utf8.decode(payload.bytes!);
                    handleReceivedSOS(data);
                  }
                },
                onPayloadTransferUpdate: (id, update) {},
              );
            },
            onConnectionResult: (id, status) {},
            onDisconnected: (id) {},
          );
        },
        onEndpointLost: (id) {},
      );
    } catch (e) {
      print("Discovery Error: $e");
    }
  }

  void handleReceivedSOS(String data) async {
    var decoded = jsonDecode(data);

    double lat = decoded['lat'];
    double lng = decoded['lng'];

    Map<String, dynamic> sos = {
      'type': 'SOS',
      'description': 'Received SOS',
      'latitude': lat,
      'longitude': lng,
      'timestamp': DateTime.now().toIso8601String(),
      'synced': 1,
    };

    if (kIsWeb) {
      var box = Hive.box('aidr_box');
      await box.add(sos);
    } else {
      Database db = await openDatabase('aidr.db');
      await db.insert('reports', sos);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("📡 SOS received & saved!"),
        backgroundColor: Colors.orange,
      ),
    );
  }

  // ------------------ UI ------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("AIDR-Net Disaster Response"),
        backgroundColor: Colors.red,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              child: Text("Report Emergency"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ReportScreen()),
                );
              },
            ),
            SizedBox(height: 20),
            ElevatedButton(
              child: Text("View Disaster Map"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => MapScreen()),
                );
              },
            ),
            SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: EdgeInsets.symmetric(vertical: 20, horizontal: 40),
              ),
              child: Text("SOS Alert"),
              onPressed: () => handleSOS(context),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------ BACKGROUND SYNC ------------------
Future<void> syncPendingSOS() async {
  var connectivity = await Connectivity().checkConnectivity();
  if (connectivity == ConnectivityResult.none) return;

  Database db = await openDatabase('aidr.db');

  List<Map<String, dynamic>> data =
      await db.query('reports', where: 'synced = 0');

  for (var report in data) {
    print("Syncing: ${report['description']}");

    await Future.delayed(Duration(seconds: 1));

    await db.update(
      'reports',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [report['id']],
    );
  }
}