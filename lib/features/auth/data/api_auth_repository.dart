import '../../../core/network/dio_client.dart';
import '../../../core/network/json_utils.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';
import '../domain/register_input.dart';

/// Autentikasi lewat API Laravel (E01, E02, E03), sesuai kontrak-api.md.
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<AuthSession> login({
    required String identifier,
    required String password,
  }) async {
    // Nomor HP dikirim dalam bentuk 08...; email dikirim apa adanya.
    final login = identifier.contains('@')
        ? identifier.trim()
        : toLocalPhone(identifier);

    final body = await _api.post(
      '/auth/login',
      data: {
        'login': login,
        'password': password,
        'device_name': 'KayaknyaBengkel Android',
      },
    );
    return AuthSession.fromJson(asJsonMap(unwrapData(body)));
  }

  @override
  Future<AppUser> register(RegisterInput input) async {
    final body = await _api.post('/auth/register', data: input.toJson());
    return AppUser.fromJson(asJsonMap(unwrapData(body)));
  }

  @override
  Future<void> logout() async {
    // Server menjawab 204 tanpa isi.
    await _api.post('/auth/logout');
  }
}