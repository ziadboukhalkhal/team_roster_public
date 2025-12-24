import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String teamId;
  final String authorId;
  final String authorName;
  final String content;
  final String? imageUrl;
  final DateTime createdAt;
  final Map<String, String> reactions; 

  PostModel({
    required this.id,
    required this.teamId,
    required this.authorId,
    required this.authorName,
    required this.content,
    this.imageUrl,
    required this.createdAt,
    this.reactions = const {},
  });

  // Get total reaction count
  int get reactionCount => reactions.length;

  // Get reaction counts by emoji
  Map<String, int> get reactionCounts {
    final counts = <String, int>{};
    for (final emoji in reactions.values) {
      counts[emoji] = (counts[emoji] ?? 0) + 1;
    }
    return counts;
  }

  // Get user's reaction (if any)
  String? getUserReaction(String userId) {
    return reactions[userId];
  }

  // Check if user has reacted
  bool hasUserReacted(String userId) {
    return reactions.containsKey(userId);
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teamId': teamId,
      'authorId': authorId,
      'authorName': authorName,
      'content': content,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'reactions': reactions,
    };
  }

  // Create from Firestore Document
  factory PostModel.fromMap(Map<String, dynamic> map, String documentId) {
    return PostModel(
      id: documentId,
      teamId: map['teamId'] ?? '',
      authorId: map['authorId'] ?? '',
      authorName: map['authorName'] ?? '',
      content: map['content'] ?? '',
      imageUrl: map['imageUrl'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      reactions: Map<String, String>.from(map['reactions'] ?? {}),
    );
  }

  // Create from Firestore DocumentSnapshot
  factory PostModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PostModel.fromMap(data, doc.id);
  }

  // Check if post has image
  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;

  // Check if image is Base64
  bool get isBase64Image {
    if (imageUrl == null) return false;
    return imageUrl!.startsWith('data:image');
  }

  // CopyWith method
  PostModel copyWith({
    String? id,
    String? teamId,
    String? authorId,
    String? authorName,
    String? content,
    String? imageUrl,
    DateTime? createdAt,
    Map<String, String>? reactions,
  }) {
    return PostModel(
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      reactions: reactions ?? this.reactions,
    );
  }
}