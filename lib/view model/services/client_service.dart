import 'package:firebase_database/firebase_database.dart';
import 'package:tailor_managment_system/model/client_model.dart';

class ClientService {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref("clients");

  //  **Create New Client in Realtime Database**
  Future<String?> createClient(ClientModel client) async {
    try {
      DatabaseReference newClientRef = _dbRef.push();
      String clientId = newClientRef.key!;
      client = client.copyWith(id: clientId); // Update ID before saving
      await newClientRef.set(client.toMap());
      return clientId;
    } catch (e) {
      print("Error creating client: $e");
      return null;
    }
  }

  // **Fetch Client by ID (Fixed _dbRef Issue)**
  Future<ClientModel?> fetchClientById(String clientId) async {
  try {
    DataSnapshot snapshot = await _dbRef.child(clientId).get();
    if (snapshot.exists && snapshot.value != null) {
      Map<String, dynamic> data = Map<String, dynamic>.from(snapshot.value as Map);

      // ✅ Convert int to double where needed
      Map<String, double> parsedMeasurements = {};
      if (data.containsKey('measurements')) {
        Map<dynamic, dynamic> rawMeasurements = Map<String, dynamic>.from(data['measurements']);
        rawMeasurements.forEach((key, value) {
          parsedMeasurements[key] = _parseToDouble(value);
        });
      }

      // ✅ Assign fixed values
      return ClientModel.fromMap({
        ...data,
        'measurements': parsedMeasurements,
      });
    }
    return null;
  } catch (e) {
    return null;
  }
}

// ✅ Helper function to safely convert int/string to double
double _parseToDouble(dynamic value) {
  if (value is int) {
    return value.toDouble();
  } else if (value is double) {
    return value;
  } else {
    return double.tryParse(value.toString()) ?? 0.0;
  }
}


  // ✅ **Update Client with Measurements**
  Future<void> updateClient(ClientModel client) async {
    try {
      await _dbRef.child(client.id).update(client.toMap());
    } catch (e) {
      print("Error updating client: $e");
    }
  }
}
