class Course {
  final int? id;
  final String code;
  final String title;
  final int credits;
  final String status;

  const Course({
    this.id,
    required this.code,
    required this.title,
    required this.credits,
    this.status = 'planned',
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    final parsedId = json['id'] as int?;
    return Course(
      id: parsedId,
      code: (json['code'] as String?) ??
          'MOB${(parsedId ?? 0).toString().padLeft(2, '0')}',
      title: json['title'] as String,
      credits: (json['credits'] as int?) ?? 2,
      status: (json['status'] as String?) ?? 'planned',
    );
  }

  Map<String, dynamic> toJson() => {
    'code': code,
    'title': title,
    'credits': credits,
    'status': status,
  };
}
