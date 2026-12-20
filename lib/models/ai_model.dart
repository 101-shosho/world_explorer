class AiModel {
  const AiModel({required this.id, required this.name});

  final String id;
  final String name;

  factory AiModel.fromJson(Map<String, dynamic> json) {
    return AiModel(
      id: json['id'] as String,
      name: (json['name'] ?? json['id']) as String,
    );
  }
}
