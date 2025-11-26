class CallSession {
  final String id;
  final String callerId;
  final String calleeId;
  final String callerUsername;
  final String calleeUsername;
  final String status;
  final String callerLanguage;
  final String calleeLanguage;
  final DateTime? startTime;
  final DateTime? endTime;
  final int? duration;

  CallSession({
    required this.id,
    required this.callerId,
    required this.calleeId,
    required this.callerUsername,
    required this.calleeUsername,
    required this.status,
    required this.callerLanguage,
    required this.calleeLanguage,
    this.startTime,
    this.endTime,
    this.duration,
  });

  factory CallSession.fromJson(Map<String, dynamic> json) {
    return CallSession(
      id: json['_id'] ?? json['id'] ?? '',
      callerId: json['callerId'] ?? '',
      calleeId: json['calleeId'] ?? '',
      callerUsername: json['callerUsername'] ?? '',
      calleeUsername: json['calleeUsername'] ?? '',
      status: json['status'] ?? 'initiating',
      callerLanguage: json['callerLanguage'] ?? 'en',
      calleeLanguage: json['calleeLanguage'] ?? 'en',
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'])
          : null,
      endTime:
          json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      duration: json['duration'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'callerId': callerId,
      'calleeId': calleeId,
      'callerUsername': callerUsername,
      'calleeUsername': calleeUsername,
      'status': status,
      'callerLanguage': callerLanguage,
      'calleeLanguage': calleeLanguage,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'duration': duration,
    };
  }
}
