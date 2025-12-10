import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/party.dart';
import '../models/guest.dart';
import '../models/photo.dart';

class RestApiService {
  // Party endpoints
  static Future<List<Party>> getParties() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.partiesEndpoint),
        headers: ApiConfig.defaultHeaders,
      ).timeout(ApiConfig.connectTimeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Party.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load parties: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching parties: $e');
    }
  }

  static Future<Party> getPartyById(String partyId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.partiesEndpoint}/$partyId'),
        headers: ApiConfig.defaultHeaders,
      ).timeout(ApiConfig.connectTimeout);

      if (response.statusCode == 200) {
        return Party.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load party: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching party: $e');
    }
  }

  static Future<Party> createParty(Party party) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.partiesEndpoint),
        headers: ApiConfig.defaultHeaders,
        body: json.encode(party.toJson()),
      ).timeout(ApiConfig.connectTimeout);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Party.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to create party: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating party: $e');
    }
  }

  static Future<Party> updateParty(String partyId, Party party) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.partiesEndpoint}/$partyId'),
        headers: ApiConfig.defaultHeaders,
        body: json.encode(party.toJson()),
      ).timeout(ApiConfig.connectTimeout);

      if (response.statusCode == 200) {
        return Party.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update party: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating party: $e');
    }
  }

  static Future<void> deleteParty(String partyId) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.partiesEndpoint}/$partyId'),
        headers: ApiConfig.defaultHeaders,
      ).timeout(ApiConfig.connectTimeout);

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete party: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting party: $e');
    }
  }

  // Guest endpoints
  static Future<List<Guest>> getGuestsByParty(String partyId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.guestsEndpoint}/party/$partyId'),
        headers: ApiConfig.defaultHeaders,
      ).timeout(ApiConfig.connectTimeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Guest.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load guests: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching guests: $e');
    }
  }

  static Future<Guest> joinParty(String partyId, Guest guest) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.guestsEndpoint}/join/$partyId'),
        headers: ApiConfig.defaultHeaders,
        body: json.encode(guest.toJson()),
      ).timeout(ApiConfig.connectTimeout);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Guest.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to join party: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error joining party: $e');
    }
  }

  // Photo endpoints
  static Future<List<Photo>> getPhotosByParty(String partyId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.photosEndpoint}/party/$partyId'),
        headers: ApiConfig.defaultHeaders,
      ).timeout(ApiConfig.connectTimeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Photo.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load photos: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching photos: $e');
    }
  }

  static Future<Photo> uploadPhoto(Photo photo, List<int> imageBytes) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.photosEndpoint}/upload'),
      );

      request.fields.addAll(photo.toJson().map((key, value) => MapEntry(key, value.toString())));
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: 'photo.jpg',
        ),
      );

      final streamedResponse = await request.send().timeout(ApiConfig.connectTimeout);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return Photo.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to upload photo: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error uploading photo: $e');
    }
  }

  // AI endpoints
  static Future<String> generateCaption(String imageUrl) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.aiEndpoint}/caption'),
        headers: ApiConfig.defaultHeaders,
        body: json.encode({'imageUrl': imageUrl}),
      ).timeout(ApiConfig.connectTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['caption'] ?? '';
      } else {
        throw Exception('Failed to generate caption: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error generating caption: $e');
    }
  }

  // Countdown endpoint
  static Future<Map<String, dynamic>> getCountdown(String partyId) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.countdownEndpoint}/$partyId'),
        headers: ApiConfig.defaultHeaders,
      ).timeout(ApiConfig.connectTimeout);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to get countdown: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching countdown: $e');
    }
  }
}
