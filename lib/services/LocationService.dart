import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class Locationservice {
  Future<String?> getLocationString(double lat, double lon) async {
    final String apiKey = dotenv.env['GEOCODE_API_KEY'] ?? '';
    final url =
        "https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lon&key=$apiKey";

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data["results"].isNotEmpty) {
        return data["results"][0]["formatted_address"];
      }
    }

    return null;
  }
}
