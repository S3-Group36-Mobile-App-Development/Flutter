import 'package:zenmind/core/network/api_client.dart';
import 'package:zenmind/core/network/api_endpoints.dart';
import 'package:zenmind/features/support/data/models/emergency_line_model.dart';
import 'package:zenmind/features/support/data/models/support_contact_model.dart';

class SupportApiService {
  final ApiClient _apiClient;

  SupportApiService({required this._apiClient});

  Future<List<SupportContactModel>> getContacts() async {
    final response = await _apiClient.get<List<dynamic>>(
      ApiEndpoints.getContactos,
    );

    final data = response.data!;
    final List<SupportContactModel> contacts = [];
    for (final item in data) {
      contacts.add(SupportContactModel.fromJson(item as Map<String, dynamic>));
    }
    return contacts;
  }

  Future<SupportContactModel> postContact({
    required SupportContactModel contact,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      ApiEndpoints.createContacto,
      data: contact.toCreateJson(),
    );

    return SupportContactModel.fromJson(response.data!);
  }

  Future<SupportContactModel> putContact({
    required SupportContactModel contact,
  }) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      ApiEndpoints.updateContacto(contact.id),
      data: contact.toCreateJson(),
    );

    return SupportContactModel.fromJson(response.data!);
  }

  Future<List<EmergencyLineModel>> getEmergencyLines() async {
    final response = await _apiClient.get<List<dynamic>>(
      ApiEndpoints.getLineasEmergencia,
    );

    final data = response.data!;
    final List<EmergencyLineModel> lines = [];
    for (final item in data) {
      lines.add(EmergencyLineModel.fromJson(item as Map<String, dynamic>));
    }
    return lines;
  }
}
