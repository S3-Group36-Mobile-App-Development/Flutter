import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';

class ProfileApiService {
  final ApiClient _apiClient;

  ProfileApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ApiEndpoints.profile,
    );
    return response.data!;
  }

  Future<void> updateProfile(Map<String, dynamic> cambios) async {
    await _apiClient.patch<Map<String, dynamic>>(
      ApiEndpoints.profile,
      data: cambios,
    );
  }

  Future<void> assignInstitution({
    required int institucionId,
    int? departamentoId,
  }) async {
    await _apiClient.put<Map<String, dynamic>>(
      ApiEndpoints.profileInstitution,
      data: {
        'institucionId': institucionId,
        if (departamentoId != null) 'departamentoId': departamentoId,
      },
    );
  }

  Future<void> deleteAccount() async {
    await _apiClient.delete<Map<String, dynamic>>(ApiEndpoints.profile);
  }

  Future<List<dynamic>> getInstitutions() async {
    final response = await _apiClient.get<List<dynamic>>(
      ApiEndpoints.institutions,
    );
    return response.data ?? const [];
  }
}
