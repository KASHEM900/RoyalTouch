class ClientUpdateCheckResponse {
  const ClientUpdateCheckResponse({
    required this.success,
    required this.exists,
    required this.canUpdate,
    required this.message,
  });

  final bool success;
  final bool exists;
  final bool canUpdate;
  final String message;

  factory ClientUpdateCheckResponse.fromJson(Map<String, dynamic> json) {
    return ClientUpdateCheckResponse(
      success: json['success'] == true,
      exists: json['exists'] == true,
      canUpdate: json['canUpdate'] == true,
      message: json['message']?.toString() ?? 'Unable to check update request.',
    );
  }
}
