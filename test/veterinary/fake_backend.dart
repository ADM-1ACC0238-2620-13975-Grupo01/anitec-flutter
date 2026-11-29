import 'package:anitec_flutter/veterinary/domain/vet_client.dart';
import 'package:dio/dio.dart';

import '../support/fakes.dart';

/// A small AniTec server for the consent flow: ranchers Ana (7) and Beto (8), the veterinarian (9),
/// and the link between them with a state that the API changes the way the real one does.
class FakeBackend {
  FakeBackend() {
    adapter = FakeAdapter({})..handler = _handle;
  }

  late final FakeAdapter adapter;

  /// Answers a request before the server logic does; return null to let the server answer.
  (int, Object?)? Function(RequestOptions options)? intercept;

  /// State of the link of the veterinarian with Ana, or null while there is none.
  String? anaLink;

  /// Id of the link of Ana; the veterinarian asked for it first.
  static const anaLinkId = 31;

  static const _herds = [
    {'id': 1, 'name': 'Los Pinos', 'ownerId': 7},
    {'id': 2, 'name': 'El Roble', 'ownerId': 8},
  ];

  static const _animals = [
    {'id': 1, 'name': 'Luna', 'status': 'Saludable', 'herdId': 1},
    {'id': 2, 'name': 'Mora', 'status': 'Observacion', 'herdId': 1},
    {'id': 3, 'name': 'DeBeto', 'status': 'Saludable', 'herdId': 2},
  ];

  (int, Object?)? _handle(RequestOptions options) {
    final forced = intercept?.call(options);
    if (forced != null) return forced;
    switch ('${options.method} ${options.path}') {
      case 'GET veterinarian/9/clients':
        return (
          200,
          [
            if (anaLink != null)
              {
                'id': anaLinkId,
                'rancherId': 7,
                'rancherName': 'Ana Pérez',
                'status': anaLink,
                'herds': anaLink == ClientStatuses.accepted ? 1 : 0,
                'animals': anaLink == ClientStatuses.accepted ? 2 : 0,
              },
          ],
        );
      case 'GET veterinarian/9/available-ranchers':
        return (
          200,
          [
            if (anaLink == null || anaLink == ClientStatuses.rejected)
              {'id': 7, 'username': 'ana', 'fullName': 'Ana Pérez'},
            {'id': 8, 'username': 'beto', 'fullName': 'Beto Díaz'},
          ],
        );
      case 'POST veterinarian/9/clients/7':
        if (anaLink == ClientStatuses.pending ||
            anaLink == ClientStatuses.accepted) {
          return (409, null);
        }
        anaLink = ClientStatuses.pending;
        return (201, {'id': anaLinkId, 'status': anaLink});
      case 'DELETE veterinarian/9/clients/7':
        anaLink = null;
        return (204, null);
      case 'GET rancher/7/veterinarian-links':
        return (
          200,
          [
            if (anaLink != null)
              {
                'id': anaLinkId,
                'veterinarianId': 9,
                'veterinarianName': 'Vera Vet',
                'veterinarianUsername': 'vet',
                'status': anaLink,
                'requestedAt': '2026-10-20T08:30:00',
              },
          ],
        );
      case 'POST rancher/7/veterinarian-links/$anaLinkId/accept':
        if (anaLink != ClientStatuses.pending) return (409, null);
        anaLink = ClientStatuses.accepted;
        return (200, {'id': anaLinkId, 'status': anaLink});
      case 'POST rancher/7/veterinarian-links/$anaLinkId/reject':
        if (anaLink != ClientStatuses.pending) return (409, null);
        anaLink = ClientStatuses.rejected;
        return (200, {'id': anaLinkId, 'status': anaLink});
      case 'POST rancher/7/veterinarian-links/$anaLinkId/revoke':
        if (anaLink != ClientStatuses.accepted) return (404, null);
        anaLink = ClientStatuses.revoked;
        return (200, {'id': anaLinkId, 'status': anaLink});
      case 'GET herds':
        return (200, _herds);
      case 'GET corrals':
        return (200, const []);
      case 'GET animals':
        return (200, _animals);
      case 'GET health-events':
        return (200, const []);
    }
    return null;
  }
}
