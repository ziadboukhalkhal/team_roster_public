import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/team_provider.dart';
import '../../../domain/providers/feed_provider.dart';
import '../../../data/models/post_model.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    final teamProvider = Provider.of<TeamProvider>(context, listen: false);
    final feedProvider = Provider.of<FeedProvider>(context, listen: false);

    final teamId = teamProvider.currentTeam?.id;
    if (teamId != null) {
      await feedProvider.loadTeamPosts(teamId);
    }
  }

  void _showCreatePostDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const CreatePostBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Feed'),
        actions: [
          Consumer2<AuthProvider, TeamProvider>(
            builder: (context, authProvider, teamProvider, child) {
              final user = authProvider.currentUser;
              final team = teamProvider.currentTeam;

              // Only coaches can create posts
              if (user != null && team != null && team.isCoach(user.uid)) {
                return IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _showCreatePostDialog,
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<FeedProvider>(
        builder: (context, feedProvider, child) {
          if (feedProvider.isLoading) {
            return const LoadingWidget(message: 'Loading posts...');
          }

          final posts = feedProvider.posts;

          if (posts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.announcement,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No announcements yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  Consumer2<AuthProvider, TeamProvider>(
                    builder: (context, authProvider, teamProvider, child) {
                      final user = authProvider.currentUser;
                      final team = teamProvider.currentTeam;

                      if (user != null && team != null && team.isCoach(user.uid)) {
                        return Column(
                          children: [
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: _showCreatePostDialog,
                              icon: const Icon(Icons.add),
                              label: const Text('Create Announcement'),
                            ),
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadPosts,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: posts.length,
              itemBuilder: (context, index) {
                return PostCard(post: posts[index]);
              },
            ),
          );
        },
      ),
    );
  }
}

class PostCard extends StatelessWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  // Available emojis for reactions
  static const List<String> availableEmojis = [
  '👍', // like
  '❤️', // love
  '😂', // laugh
  '🎉', // celebrate
  '⚽', // soccer
  '🔥', // fire
  '👏', // clap
  '💪', // strong
  '😢', // sad
  '😡', // angry
  '😮', // surprised
  '😔', // disappointed
  '🤯', // mind blown
  '🤨', // confused
];


  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, y • h:mm a');

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Text(
                    post.authorName[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        dateFormat.format(post.createdAt),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Consumer2<AuthProvider, TeamProvider>(
                  builder: (context, authProvider, teamProvider, child) {
                    final user = authProvider.currentUser;
                    final team = teamProvider.currentTeam;

                    // Show delete button if user is author or a coach
                    if (user != null &&
                        (user.uid == post.authorId ||
                            (team != null && team.isCoach(user.uid)))) {
                      return IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _showDeleteDialog(context),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              post.content,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          const SizedBox(height: 12),

          // Image (if exists)
          if (post.hasImage) ...[
            if (post.isBase64Image)
              Image.memory(
                base64Decode(post.imageUrl!.split(',')[1]),
                width: double.infinity,
                fit: BoxFit.cover,
              )
            else
              Image.network(
                post.imageUrl!,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.grey[200],
                    child: const Center(
                      child: Text('Failed to load image'),
                    ),
                  );
                },
              ),
            const SizedBox(height: 12),
          ],

          // Reactions Summary
          if (post.reactionCount > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: post.reactionCounts.entries.map((entry) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(entry.key, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 4),
                        Text(
                          '${entry.value}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          
          const SizedBox(height: 8),
          const Divider(height: 1),

          // Reaction Bar
          Consumer2<AuthProvider, TeamProvider>(
            builder: (context, authProvider, teamProvider, child) {
              final user = authProvider.currentUser;
              if (user == null) return const SizedBox.shrink();

              final userReaction = post.getUserReaction(user.uid);

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    // React Button
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => _showReactionPicker(context, user.uid, teamProvider.currentTeam?.id),
                        icon: Text(
                          userReaction ?? '👍',
                          style: const TextStyle(fontSize: 18),
                        ),
                        label: Text(
                          userReaction != null ? 'Change' : 'React',
                          style: TextStyle(
                            color: userReaction != null ? Colors.blue : Colors.grey[700],
                            fontWeight: userReaction != null ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showReactionPicker(BuildContext context, String userId, String? teamId) {
    if (teamId == null) return;

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'React to this post',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: availableEmojis.map((emoji) {
                final isSelected = post.getUserReaction(userId) == emoji;
                
                return InkWell(
                  onTap: () async {
                    Navigator.pop(context);
                    final feedProvider = Provider.of<FeedProvider>(context, listen: false);
                    
                    await feedProvider.toggleReaction(
                      postId: post.id,
                      userId: userId,
                      emoji: emoji,
                      teamId: teamId,
                    );
                  },
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.blue[100] : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected ? Border.all(color: Colors.blue, width: 2) : null,
                    ),
                    child: Center(
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 32),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeleteDialog(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Post'),
        content: const Text('Are you sure you want to delete this post?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final teamProvider = Provider.of<TeamProvider>(context, listen: false);
      final feedProvider = Provider.of<FeedProvider>(context, listen: false);

      final success = await feedProvider.deletePost(
        post.id,
        teamProvider.currentTeam!.id,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Post deleted' : 'Failed to delete post'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }
}
class CreatePostBottomSheet extends StatefulWidget {
  const CreatePostBottomSheet({super.key});

  @override
  State<CreatePostBottomSheet> createState() => _CreatePostBottomSheetState();
}

class _CreatePostBottomSheetState extends State<CreatePostBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _contentController = TextEditingController();
  final _imageUrlController = TextEditingController();

  @override
  void dispose() {
    _contentController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _handleCreatePost() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final teamProvider = Provider.of<TeamProvider>(context, listen: false);
    final feedProvider = Provider.of<FeedProvider>(context, listen: false);

    final user = authProvider.currentUser;
    final team = teamProvider.currentTeam;

    if (user == null || team == null) return;

    final success = await feedProvider.createPost(
      teamId: team.id,
      authorId: user.uid,
      authorName: user.name,
      content: _contentController.text.trim(),
      imageUrl: _imageUrlController.text.trim().isEmpty
          ? null
          : _imageUrlController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Post created successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(feedProvider.errorMessage ?? 'Failed to create post'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Create Announcement',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            // Content
            CustomTextField(
              label: 'Message',
              hint: 'What would you like to announce?',
              controller: _contentController,
              maxLines: 4,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a message';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Image URL (Optional)
            CustomTextField(
              label: 'Image URL (Optional)',
              hint: 'https://example.com/image.jpg',
              controller: _imageUrlController,
              prefixIcon: const Icon(Icons.image),
            ),
            const SizedBox(height: 8),
            const Text(
              'You can add an image URL or leave it empty',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // Post Button
            Consumer<FeedProvider>(
              builder: (context, feedProvider, child) {
                return CustomButton(
                  text: 'Post',
                  onPressed: _handleCreatePost,
                  isLoading: feedProvider.isLoading,
                );
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}