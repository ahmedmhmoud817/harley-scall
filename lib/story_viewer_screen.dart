import 'dart:async';
import 'package:flutter/material.dart';

class HarleyStoryItem {
  final String id;
  final String username;
  final String imageUrl;
  final String caption;
  final String timeAgo;
  int likes;
  bool isLiked;
  final List<String> comments;

  HarleyStoryItem({
    required this.id,
    required this.username,
    required this.imageUrl,
    required this.caption,
    required this.timeAgo,
    this.likes = 0,
    this.isLiked = false,
    List<String>? comments,
  }) : comments = comments ?? [];
}

class HarleyStoryViewerScreen extends StatefulWidget {
  final HarleyStoryItem story;
  final Function(HarleyStoryItem updatedStory) onStoryUpdated;

  const HarleyStoryViewerScreen({
    super.key,
    required this.story,
    required this.onStoryUpdated,
  });

  @override
  State<HarleyStoryViewerScreen> createState() => _HarleyStoryViewerScreenState();
}

class _HarleyStoryViewerScreenState extends State<HarleyStoryViewerScreen> {
  final Color neonGreen = const Color(0xFF00FF41);
  final Color neonCyan = const Color(0xFF00F3FF);
  final TextEditingController _commentController = TextEditingController();

  double _progress = 0.0;
  Timer? _timer;
  late HarleyStoryItem _currentStory;

  @override
  void initState() {
    super.initState();
    _currentStory = widget.story;
    _startStoryTimer();
  }

  void _startStoryTimer() {
    _timer?.cancel();
    const totalDurationMs = 7000; // 7 ثواني لكل استوري
    const tickMs = 50;
    final step = tickMs / totalDurationMs;

    _timer = Timer.periodic(const Duration(milliseconds: tickMs), (timer) {
      if (!mounted) return;
      setState(() {
        _progress += step;
        if (_progress >= 1.0) {
          _progress = 1.0;
          _timer?.cancel();
          widget.onStoryUpdated(_currentStory);
          Navigator.pop(context);
        }
      });
    });
  }

  void _toggleLike() {
    setState(() {
      _currentStory.isLiked = !_currentStory.isLiked;
      _currentStory.likes += _currentStory.isLiked ? 1 : -1;
    });
    widget.onStoryUpdated(_currentStory);
  }

  void _sendComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _currentStory.comments.add(text);
      _commentController.clear();
    });
    widget.onStoryUpdated(_currentStory);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF0D1117),
        content: Text(
          "COMMENT_SENT >> $text",
          style: TextStyle(color: neonGreen),
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _openCommentsSheet() {
    _timer?.cancel();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0B0E14),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        side: BorderSide(color: neonCyan.withOpacity(0.5)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "// COMMENTS (${_currentStory.comments.length})",
                    style: TextStyle(color: neonCyan, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: _currentStory.comments.isEmpty
                        ? Text(
                            "No comments yet. Be first...",
                            style: TextStyle(color: Colors.grey[500]),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: _currentStory.comments.length,
                            itemBuilder: (_, i) => ListTile(
                              dense: true,
                              leading: Icon(Icons.terminal, color: neonGreen, size: 18),
                              title: Text(
                                _currentStory.comments[i],
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      if (mounted) _startStoryTimer();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onLongPressStart: (_) => _timer?.cancel(),
        onLongPressEnd: (_) => _startStoryTimer(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // صورة الاستوري
            Image.network(
              _currentStory.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFF0A0D12),
                child: Center(
                  child: Icon(Icons.broken_image, color: neonCyan, size: 60),
                ),
              ),
            ),

            // تدرج داكن علوي وسفلي لوضوح النصوص والأزرار
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.75),
                    Colors.transparent,
                    Colors.black.withOpacity(0.88),
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
              ),
            ),

            // الشريط العلوي (مؤشر الوقت + اسم صاحب الاستوري)
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _progress,
                        minHeight: 3.5,
                        backgroundColor: Colors.white24,
                        valueColor: AlwaysStoppedAnimation<Color>(neonGreen),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: neonGreen.withOpacity(0.2),
                          child: Icon(Icons.person, color: neonGreen, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentStory.username,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _currentStory.timeAgo,
                                style: TextStyle(color: neonCyan, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () {
                            widget.onStoryUpdated(_currentStory);
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // الكابشن + خانة الكومنت + زرار اللايك في الأسفل
            Positioned(
              left: 12,
              right: 12,
              bottom: 16,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_currentStory.caption.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          _currentStory.caption,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        // حقل كتابة كومنت / رد على الاستوري
                        Expanded(
                          child: TextField(
                            controller: _commentController,
                            onTap: () => _timer?.cancel(),
                            onSubmitted: (_) {
                              _sendComment();
                              _startStoryTimer();
                            },
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: "Write comment...",
                              hintStyle: const TextStyle(color: Colors.white54, fontSize: 13),
                              filled: true,
                              fillColor: const Color(0xFF0D1117).withOpacity(0.9),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(color: neonCyan.withOpacity(0.5)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide(color: neonGreen),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(Icons.send, color: neonCyan, size: 20),
                                onPressed: () {
                                  _sendComment();
                                  _startStoryTimer();
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // زر عرض الكومنتات
                        GestureDetector(
                          onTap: _openCommentsSheet,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF0D1117),
                              border: Border.all(color: neonCyan.withOpacity(0.6)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.chat_bubble_outline, color: neonCyan, size: 18),
                                const SizedBox(width: 3),
                                Text(
                                  "${_currentStory.comments.length}",
                                  style: TextStyle(color: neonCyan, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // زر اللايك النيون
                        GestureDetector(
                          onTap: _toggleLike,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              color: _currentStory.isLiked
                                  ? neonGreen.withOpacity(0.22)
                                  : const Color(0xFF0D1117),
                              border: Border.all(
                                color: _currentStory.isLiked ? neonGreen : Colors.white38,
                              ),
                              boxShadow: _currentStory.isLiked
                                  ? [BoxShadow(color: neonGreen.withOpacity(0.5), blurRadius: 12)]
                                  : [],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _currentStory.isLiked
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: _currentStory.isLiked ? neonGreen : Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  "${_currentStory.likes}",
                                  style: TextStyle(
                                    color: _currentStory.isLiked ? neonGreen : Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
