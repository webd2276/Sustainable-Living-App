import 'package:flutter/material.dart';

import '../../../shared/widgets/glass_card.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final List<_CommunityPost> _posts = [
    _CommunityPost(
      author: 'Maya',
      body: 'Shared a plastic-free grocery routine',
      likes: 38,
      comments: ['I am trying this for my next grocery run.'],
    ),
    _CommunityPost(
      author: 'Omar',
      body: 'Organizing a weekend park cleanup',
      likes: 24,
      comments: ['Which park are you meeting at?'],
    ),
    _CommunityPost(
      author: 'Lina',
      body: 'Asked for solar installer recommendations',
      likes: 17,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreatePostSheet,
        tooltip: 'Create post',
        child: const Icon(Icons.edit_outlined),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _posts.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final post = _posts[index];
          return GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    child: Icon(Icons.person_outline),
                  ),
                  title: Text(post.author),
                  subtitle: Text(post.body),
                  trailing: IconButton(
                    tooltip: 'Report content',
                    onPressed: () => _reportPost(post),
                    icon: const Icon(Icons.flag_outlined),
                  ),
                ),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => _toggleLike(post),
                      icon: Icon(
                        post.liked ? Icons.favorite : Icons.favorite_border,
                      ),
                      label: Text('${post.likes}'),
                    ),
                    TextButton.icon(
                      onPressed: () => _showCommentsSheet(post),
                      icon: const Icon(Icons.comment_outlined),
                      label: Text(
                        post.comments.isEmpty
                            ? 'Comment'
                            : 'Comment ${post.comments.length}',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _toggleLike(_CommunityPost post) {
    setState(() {
      post.liked = !post.liked;
      post.likes += post.liked ? 1 : -1;
    });
  }

  void _reportPost(_CommunityPost post) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Reported ${post.author}\'s post.')));
  }

  void _showCreatePostSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _CreatePostSheet(
        onCreate: (author, body) {
          setState(() {
            _posts.insert(0, _CommunityPost(author: author, body: body));
          });
        },
      ),
    );
  }

  void _showCommentsSheet(_CommunityPost post) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _CommentsSheet(
        post: post,
        onComment: (comment) {
          setState(() => post.comments.add(comment));
        },
      ),
    );
  }
}

class _CommunityPost {
  _CommunityPost({
    required this.author,
    required this.body,
    this.likes = 0,
    List<String>? comments,
  }) : comments = comments ?? [];

  final String author;
  final String body;
  int likes;
  bool liked = false;
  final List<String> comments;
}

class _CreatePostSheet extends StatefulWidget {
  const _CreatePostSheet({required this.onCreate});

  final void Function(String author, String body) onCreate;

  @override
  State<_CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<_CreatePostSheet> {
  final _author = TextEditingController(text: 'You');
  final _body = TextEditingController();

  @override
  void dispose() {
    _author.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Create post', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _author,
            decoration: const InputDecoration(
              labelText: 'Name',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _body,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Post',
              prefixIcon: Icon(Icons.edit_outlined),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.send_outlined),
            label: const Text('Post'),
          ),
        ],
      ),
    );
  }

  void _save() {
    final author = _author.text.trim();
    final body = _body.text.trim();
    if (author.isEmpty || body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your name and post text.')),
      );
      return;
    }

    widget.onCreate(author, body);
    Navigator.of(context).pop();
  }
}

class _CommentsSheet extends StatefulWidget {
  const _CommentsSheet({required this.post, required this.onComment});

  final _CommunityPost post;
  final void Function(String comment) onComment;

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Comments', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(widget.post.body),
          const SizedBox(height: 16),
          if (widget.post.comments.isEmpty)
            const Text('No comments yet.')
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 180),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: widget.post.comments.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, index) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.comment_outlined),
                  title: Text(widget.post.comments[index]),
                ),
              ),
            ),
          const SizedBox(height: 12),
          TextField(
            controller: _comment,
            decoration: const InputDecoration(
              labelText: 'Add a comment',
              prefixIcon: Icon(Icons.chat_bubble_outline),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.send_outlined),
            label: const Text('Comment'),
          ),
        ],
      ),
    );
  }

  void _save() {
    final comment = _comment.text.trim();
    if (comment.isEmpty) {
      return;
    }

    widget.onComment(comment);
    setState(_comment.clear);
  }
}
