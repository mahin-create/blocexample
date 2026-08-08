class FileModel {
  final String id;
  final String userId;
  final String fileName;
  final String storagePath;
  final int size;
  final DateTime createdAt;
  FileModel({
    required this.id,
    required this.userId,
    required this.fileName,
    required this.storagePath,
    required this.size,
    required this.createdAt,
  });

  factory FileModel.fromJson(Map<String, dynamic> json) {
    return FileModel(
      id: json['id'],
      userId: json['user_id'],
      fileName: json['file_name'],
      storagePath: json['storage_path'],
      size: json['size'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'file_name': fileName,
      'storage_path': storagePath,
      'size': size,
      'created_at': createdAt,
    };
  }
}
