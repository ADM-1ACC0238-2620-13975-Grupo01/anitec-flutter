// Feature context: consent data access of the rancher over the API.

import 'package:dio/dio.dart';

import '../../core/network/app_error.dart';
import '../../core/network/json_reader.dart';
import '../../core/session/session_reader.dart';
import '../../core/session/user_session.dart';
import '../domain/consent.dart';
import '../domain/consent_repository.dart';

/// Reads a link of `rancher/{id}/veterinarian-links`.
VeterinarianLink veterinarianLinkFromJson(Map<String, dynamic> json) =>
    VeterinarianLink(
      id: json.intOf('id'),
      veterinarianId: json.intOrNull('veterinarianId') ?? 0,
      veterinarianName: json.stringOf('veterinarianName'),
      veterinarianUsername: json.stringOf('veterinarianUsername'),
      status: LinkStatus.parse(json.stringOf('status')),
      requestedAt: json.stringOf('requestedAt'),
    );

/// [ConsentRepository] over `rancher/{id}/veterinarian-links`.
class ConsentRepositoryImpl implements ConsentRepository {
  const ConsentRepositoryImpl(this._dio, this._session);

  final Dio _dio;
  final SessionReader _session;

  /// The signed-in rancher, or an `UnauthorizedError` when there is none or the user is a veterinarian.
  String _base() {
    final session = _session();
    if (session == null || session.role != UserRole.rancher) {
      throw const AppException(UnauthorizedError());
    }
    return 'rancher/${session.userId}/veterinarian-links';
  }

  @override
  Future<List<VeterinarianLink>> links() async {
    final base = _base();
    return guardApi(() async {
      final response = await _dio.get<Object?>(base);
      return jsonList(response.data).map(veterinarianLinkFromJson).toList();
    });
  }

  @override
  Future<void> accept(int linkId) => _answer(linkId, 'accept');

  @override
  Future<void> reject(int linkId) => _answer(linkId, 'reject');

  @override
  Future<void> revoke(int linkId) => _answer(linkId, 'revoke');

  Future<void> _answer(int linkId, String action) async {
    final base = _base();
    await guardApi(() => _dio.post<Object?>('$base/$linkId/$action'));
  }
}
