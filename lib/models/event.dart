// lib/models/event.dart
// Ghi chú: Model Event phù hợp với Strapi v4+ dạng flat (không có attributes)

class Event {
  final int id;
  final String name;
  final String description;
  // Bạn có thể thêm các field khác nếu cần
  // final DateTime? date;
  // final String? documentId;

  Event({
    required this.id,
    required this.name,
    required this.description,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    // In ra để debug (sẽ thấy trong log khi chạy app)
    print('🔍 Parse Event JSON:');
    print(json);

    return Event(
      id: json['id'] as int,
      // Lấy trực tiếp từ json, không qua attributes
      name: json['name'] as String? ?? 'Không có tên',
      description: json['description'] as String? ?? 'Không có mô tả',
    );
  }
}