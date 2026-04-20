import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/member_meeting.dart';

abstract class MemberMeetingsRepository {
  Future<List<MemberMeeting>> fetchMeetings({int perPage});

  Future<MemberMeeting> fetchMeetingDetails({required int meetingId});
}

class MemberMeetingsRepositoryImpl implements MemberMeetingsRepository {
  MemberMeetingsRepositoryImpl({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<List<MemberMeeting>> fetchMeetings({int perPage = 100}) async {
    final response = await _apiClient.get(
      '/api/v1/meetings',
      queryParameters: <String, dynamic>{'per_page': perPage},
    );

    final Object? payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide pour les reunions.');
    }

    final Object? rows = payload['data'];
    if (rows is! List) {
      throw ApiException('Liste des reunions introuvable.');
    }

    return rows
        .whereType<Map<String, dynamic>>()
        .map(MemberMeeting.fromJson)
        .toList(growable: false);
  }

  @override
  Future<MemberMeeting> fetchMeetingDetails({required int meetingId}) async {
    final response = await _apiClient.get('/api/v1/meetings/$meetingId');

    final Object? payload = response.data;
    if (payload is! Map<String, dynamic>) {
      throw ApiException('Reponse serveur invalide pour la reunion.');
    }

    final Object? data = payload['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException('Detail de reunion introuvable.');
    }

    return MemberMeeting.fromJson(data);
  }
}
