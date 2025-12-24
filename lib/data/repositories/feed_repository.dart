import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post_model.dart';
import '../../core/constants/app_constants.dart';

class FeedRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create post
  Future<PostModel> createPost({
    required String teamId,
    required String authorId,
    required String authorName,
    required String content,
    String? imageUrl,
  }) async {
    try {
      final postDoc = _firestore.collection(AppConstants.postsCollection).doc();

      final post = PostModel(
        id: postDoc.id,
        teamId: teamId,
        authorId: authorId,
        authorName: authorName,
        content: content,
        imageUrl: imageUrl,
        createdAt: DateTime.now(),
      );

      await postDoc.set(post.toMap());
      return post;
    } catch (e) {
      throw 'Failed to create post: $e';
    }
  }

  // Get all posts for a team
  Future<List<PostModel>> getTeamPosts(String teamId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.postsCollection)
          .where('teamId', isEqualTo: teamId)
          .get();

      final posts = snapshot.docs
          .map((doc) => PostModel.fromDocument(doc))
          .toList();

      // Sort by creation date (newest first)
      posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return posts;
    } catch (e) {
      throw 'Failed to get posts: $e';
    }
  }

  // Stream team posts
  Stream<List<PostModel>> streamTeamPosts(String teamId) {
    return _firestore
        .collection(AppConstants.postsCollection)
        .where('teamId', isEqualTo: teamId)
        .snapshots()
        .map((snapshot) {
      final posts = snapshot.docs
          .map((doc) => PostModel.fromDocument(doc))
          .toList();

      // Sort by creation date (newest first)
      posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return posts;
    });
  }

  // Update post
  Future<void> updatePost({
    required String postId,
    String? content,
    String? imageUrl,
  }) async {
    try {
      final updates = <String, dynamic>{};

      if (content != null) updates['content'] = content;
      if (imageUrl != null) updates['imageUrl'] = imageUrl;

      await _firestore
          .collection(AppConstants.postsCollection)
          .doc(postId)
          .update(updates);
    } catch (e) {
      throw 'Failed to update post: $e';
    }
  }

  // Delete post
  Future<void> deletePost(String postId) async {
    try {
      await _firestore
          .collection(AppConstants.postsCollection)
          .doc(postId)
          .delete();
    } catch (e) {
      throw 'Failed to delete post: $e';
    }
  }



  // Add or update reaction to a post
Future<void> toggleReaction({
  required String postId,
  required String userId,
  required String emoji,
}) async {
  try {
    final postDoc = _firestore.collection(AppConstants.postsCollection).doc(postId);
    
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(postDoc);
      
      if (!snapshot.exists) {
        throw 'Post not found';
      }
      
      final post = PostModel.fromDocument(snapshot);
      final reactions = Map<String, String>.from(post.reactions);
      
      // If user already reacted with the same emoji, remove it
      if (reactions[userId] == emoji) {
        reactions.remove(userId);
      } else {
        // Otherwise, add/update reaction
        reactions[userId] = emoji;
      }
      
      transaction.update(postDoc, {'reactions': reactions});
    });
  } catch (e) {
    throw 'Failed to update reaction: $e';
  }
}

// Remove reaction from a post
Future<void> removeReaction({
  required String postId,
  required String userId,
}) async {
  try {
    await _firestore.collection(AppConstants.postsCollection).doc(postId).update({
      'reactions.$userId': FieldValue.delete(),
    });
  } catch (e) {
    throw 'Failed to remove reaction: $e';
  }
}
}