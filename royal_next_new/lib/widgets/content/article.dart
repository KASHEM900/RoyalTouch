class Article {
  final String category;
  final String title;
  final String subtitle;
  final String date;
  final String avatar;
  final String writer;
  final String picture;
  final String content;

  Article({
    required this.category,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.writer,
    required this.avatar,
    required this.picture,
    required this.content,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      category: json['category'] ?? '',
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      date: json['date'] ?? '',
      writer: json['writer'] ?? '',
      avatar: json['avatar'] ?? '',
      picture: json['picture'] ?? '',
      content: json['content'] ?? '',
    );
  }
}
