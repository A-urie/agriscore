class ReportModel {
  final String id;
  final String title;
  final String format;
  final String content;
  final DateTime date;

  ReportModel({
    required this.id,
    required this.title,
    required this.format,
    required this.content,
    required this.date,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) => ReportModel(
        id: json['id'],
        title: json['title'],
        format: json['format'],
        content: json['content'],
        date: DateTime.parse(json['date']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'format': format,
        'content': content,
        'date': date.toIso8601String(),
      };
}
