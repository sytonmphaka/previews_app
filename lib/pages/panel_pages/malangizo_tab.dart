import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'zanyengo_post_detail.dart';

class MalangizoTab extends StatefulWidget {
  const MalangizoTab({super.key});

  @override
  State<MalangizoTab> createState() => _MalangizoTabState();
}

class _MalangizoTabState extends State<MalangizoTab> {
  bool isLoading = true;
  List posts = [];
  Timer? _refreshTimer;

  final String apiBaseUrl = "http://127.0.0.1:8000";

  @override
  void initState() {
    super.initState();
    fetchPosts();

    // Refresh every 10 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      fetchPosts(silent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchPosts({bool silent = false}) async {
    try {
      final res = await http.get(Uri.parse("$apiBaseUrl/posts"));
      if (res.statusCode == 200) {
        final List newPosts = json.decode(res.body);
        if (mounted) {
          setState(() {
            posts = newPosts;
            if (!silent) isLoading = false;
          });
        }
      }
    } catch (_) {
      if (!silent && mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (posts.isEmpty) {
      return const Center(child: Text("No Zanyengo posts yet"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: posts.length,
      itemBuilder: (context, index) => _postCard(posts[index]),
    );
  }

  Widget _postCard(dynamic post) {
    final String title =
        (post["title"] != null && post["title"].toString().trim().isNotEmpty)
            ? post["title"]
            : "Zanyengo Update";

    final String content =
        (post["content"] != null && post["content"].toString().trim().isNotEmpty)
            ? post["content"]
            : "";

    final String? imageUrl =
        (post["image_url"] != null && post["image_url"].toString().trim().isNotEmpty)
            ? post["image_url"]
            : null;

    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ZanyengoPostDetail(postId: post["id"].toString()),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              if (content.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  content.length > 100 ? "${content.substring(0, 100)}..." : content,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
              if (imageUrl != null) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    imageUrl,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
