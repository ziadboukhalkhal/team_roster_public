import 'package:flutter/foundation.dart';
import '../../data/models/post_model.dart';
import '../../data/repositories/feed_repository.dart';

class FeedProvider with ChangeNotifier {
  final FeedRepository _feedRepository = FeedRepository();

  List<PostModel> _posts = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<PostModel> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Create post
  Future<bool> createPost({
    required String teamId,
    required String authorId,
    required String authorName,
    required String content,
    String? imageUrl,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _feedRepository.createPost(
        teamId: teamId,
        authorId: authorId,
        authorName: authorName,
        content: content,
        imageUrl: imageUrl,
      );

      await loadTeamPosts(teamId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Load all posts for a team
  Future<void> loadTeamPosts(String teamId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _posts = await _feedRepository.getTeamPosts(teamId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete post
  Future<bool> deletePost(String postId, String teamId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _feedRepository.deletePost(postId);
      await loadTeamPosts(teamId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear posts (for logout)
  void clearPosts() {
    _posts = [];
    notifyListeners();
  }


  // Toggle reaction on a post
Future<bool> toggleReaction({
  required String postId,
  required String userId,
  required String emoji,
  required String teamId,
}) async {
  _errorMessage = null;

  try {
    await _feedRepository.toggleReaction(
      postId: postId,
      userId: userId,
      emoji: emoji,
    );

    // Reload posts to get updated reactions
    await loadTeamPosts(teamId);
    
    return true;
  } catch (e) {
    _errorMessage = e.toString();
    notifyListeners();
    return false;
  }
}

// Remove reaction from a post
Future<bool> removeReaction({
  required String postId,
  required String userId,
  required String teamId,
}) async {
  _errorMessage = null;

  try {
    await _feedRepository.removeReaction(
      postId: postId,
      userId: userId,
    );

    await loadTeamPosts(teamId);
    
    return true;
  } catch (e) {
    _errorMessage = e.toString();
    notifyListeners();
    return false;
  }
}
}