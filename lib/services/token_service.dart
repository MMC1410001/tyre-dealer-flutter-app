
// ==================== services/token_service.dart ====================
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ConnectionDetails {
  final String serverUrl;
  final String roomName;
  final String participantName;
  final String participantToken;

  ConnectionDetails({
    required this.serverUrl,
    required this.roomName,
    required this.participantName,
    required this.participantToken,
  });

  factory ConnectionDetails.fromJson(Map<String, dynamic> json) {
    return ConnectionDetails(
      serverUrl: json['serverUrl'],
      roomName: json['roomName'],
      participantName: json['participantName'],
      participantToken: json['participantToken'],
    );
  }

  @override
  String toString() {
    return 'ConnectionDetails(serverUrl: $serverUrl, roomName: $roomName, participantName: $participantName, participantToken: [REDACTED])';
  }
}

class TokenService extends ChangeNotifier {
  final String customTokenServerUrl = "https://api.example.com/getToken";
  // final String customTokenServerUrl = "http://localhost:8082/getToken"; // For local testing

  Future<ConnectionDetails?> fetchConnectionDetailsFromCustomServer({
    required String roomName,
    required String participantName,
  }) async {
    final uri = Uri.parse(customTokenServerUrl).replace(queryParameters: {
      'room': roomName,
      'identity': participantName,
      'name': participantName,
    });

    try {
      debugPrint('Requesting token from: $uri');
      
      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 10));

      debugPrint('Token response status: ${response.statusCode}');
      debugPrint('Token response body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = jsonDecode(response.body);
        final token = data['token'];
        
        if (token == null) {
          debugPrint('Token not found in server response.');
          return null;
        }

        return ConnectionDetails(
          serverUrl: "wss://generic-saudi-412w88gi.livekit.cloud",
          roomName: roomName,
          participantName: participantName,
          participantToken: token,
        );
      } else {
        debugPrint('Error fetching token: ${response.statusCode}, ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Failed to connect to token server: $e');
      return null;
    }
  }

  Future<ConnectionDetails?> fetchConnectionDetails({
    required String roomName,
    required String participantName,
  }) async {
    return await fetchConnectionDetailsFromCustomServer(
      roomName: roomName,
      participantName: participantName,
    );
  }
}