import 'dart:convert';
import 'package:http/http.dart' as http;

class HomeBeaconAnnouncement {
  const HomeBeaconAnnouncement({required this.id, required this.title, required this.message, required this.kind, this.startsAt, this.endsAt});
  final String id, title, message, kind;
  final DateTime? startsAt, endsAt;
  factory HomeBeaconAnnouncement.fromJson(Map<String, dynamic> json) => HomeBeaconAnnouncement(
    id: (json['id'] ?? '').toString(), title: (json['title'] ?? 'Announcement').toString(),
    message: (json['message'] ?? '').toString(), kind: (json['kind'] ?? 'info').toString(),
    startsAt: DateTime.tryParse((json['starts_at'] ?? '').toString()),
    endsAt: DateTime.tryParse((json['ends_at'] ?? '').toString()),
  );
}
class HomeBeaconConfig {
  const HomeBeaconConfig({required this.maintenanceMode, required this.maintenanceMessage, required this.feedbackEnabled, required this.discoverableCount});
  final bool maintenanceMode, feedbackEnabled;
  final String maintenanceMessage;
  final int discoverableCount;
  factory HomeBeaconConfig.fromJson(Map<String, dynamic> json) => HomeBeaconConfig(
    maintenanceMode: json['maintenance_mode'] == true,
    maintenanceMessage: (json['maintenance_message'] ?? '').toString(),
    feedbackEnabled: json['feedback_enabled'] == true,
    discoverableCount: (json['discoverable_count'] as num?)?.toInt() ?? 0,
  );
}
class HomeBeaconService {
  static const projectId = 'b598015e-5552-4992-868e-35a09b18dfa9';
  static const supabaseUrl = 'https://suaukmetnxjciwmejofj.supabase.co';
  static const publishableKey = 'sb_publishable_nHxMdQ3LWqSOVOjxZHDWhQ_T8f0uZO-';
  static const _timeout = Duration(seconds: 18);
  final http.Client _client;
  HomeBeaconService({http.Client? client}) : _client = client ?? http.Client();
  Future<dynamic> _rpc(String function, Map<String, dynamic> body) async {
    final response = await _client.post(Uri.parse('$supabaseUrl/rest/v1/rpc/$function'),
      headers: {'apikey': publishableKey, 'Content-Type': 'application/json'},
      body: jsonEncode(body)).timeout(_timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Home Beacon request failed (' + response.statusCode.toString() + ').');
    }
    return jsonDecode(response.body);
  }
  Future<List<HomeBeaconAnnouncement>> fetchAnnouncements() async {
    final data = await _rpc('home_beacon_public_feed', {'p_project_id': projectId});
    if (data is! List) return [];
    return data.whereType<Map<String, dynamic>>().map(HomeBeaconAnnouncement.fromJson).toList();
  }
  Future<HomeBeaconConfig> fetchConfig() async {
    final data = await _rpc('home_beacon_public_config', {'p_project_id': projectId});
    if (data is Map<String, dynamic>) return HomeBeaconConfig.fromJson(data);
    if (data is List && data.isNotEmpty && data.first is Map<String, dynamic>) return HomeBeaconConfig.fromJson(data.first as Map<String, dynamic>);
    throw Exception('Home Beacon returned an invalid configuration.');
  }
  Future<bool> submitFeedback({required String category, required String message, required String senderName}) async {
    final data = await _rpc('home_beacon_submit_feedback', {'p_project_id': projectId, 'p_category': category, 'p_message': message, 'p_sender_name': senderName, 'p_website': ''});
    return data == true;
  }
  void close() => _client.close();
}
