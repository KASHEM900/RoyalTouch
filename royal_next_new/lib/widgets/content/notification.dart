class NotificationItemData {
  final String title;
  final String subtitle;
  final String date;


  NotificationItemData({
    required this.title,
    required this.subtitle,
    required this.date,

  });

  factory NotificationItemData.fromJson(Map<String, dynamic> json) {
    return NotificationItemData(
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      date: json['date'] ?? '',
    );
  }
}
