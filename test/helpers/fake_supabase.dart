import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A stand-in Supabase server. GET returns the rows set in [tables] (filters
/// are ignored) or `[]`; writes succeed with no body; RPCs can be scripted in
/// [rpcs]. Every request is recorded in [requests].
class FakeSupabase {
  final tables = <String, List<Map<String, dynamic>>>{};
  final rpcs = <String, http.Response Function(Map<String, dynamic> body)>{};
  final requests = <http.Request>[];
  Object? throwOnRpc; // e.g. a SocketException: the phone is offline

  late final SupabaseClient client = SupabaseClient(
    'http://fake.supabase.local',
    'test-key',
    httpClient: MockClient((request) async {
      final response = await _answer(request);
      // postgrest reads the request back from the response.
      return http.Response(
        response.body,
        response.statusCode,
        headers: response.headers,
        request: request,
      );
    }),
  );

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request);
    final path = request.url.pathSegments;
    final isRpc = path.length >= 4 && path[2] == 'rpc';
    if (isRpc) {
      if (throwOnRpc != null) throw throwOnRpc!;
      final name = path[3];
      final handler = rpcs[name];
      if (handler != null) {
        return handler(
          request.body.isEmpty
              ? {}
              : jsonDecode(request.body) as Map<String, dynamic>,
        );
      }
      return http.Response('', 204);
    }
    if (request.method == 'GET') {
      return http.Response(
        jsonEncode(tables[path.last] ?? const []),
        200,
        headers: {'content-type': 'application/json'},
      );
    }
    return http.Response('', 204);
  }

  List<http.Request> rpcCalls(String name) => requests
      .where((r) => r.url.path.endsWith('/rpc/$name'))
      .toList(growable: false);

  static http.Response postgresError(String code, String message) =>
      http.Response(
        jsonEncode({
          'code': code,
          'message': message,
          'details': null,
          'hint': null,
        }),
        400,
        headers: {'content-type': 'application/json'},
      );
}
