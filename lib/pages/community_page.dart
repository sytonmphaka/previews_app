// lib/pages/community_page.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'community_post_detail.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  bool isLoading = true;
  List posts = [];
  Timer? _refreshTimer;

  final String apiBaseUrl = "http://127.0.0.1:8000";

  @override
  void initState() {
    super.initState();
    fetchPosts();

    // 🔄 Auto refresh every 10 seconds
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
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Community",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.green.shade800,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : posts.isEmpty
              ? const Center(child: Text("No community posts yet"))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    return _postCard(posts[index]);
                  },
                ),
    );
  }

  // ================= POST CARD =================
  Widget _postCard(dynamic post) {
    final String title =
        (post["title"] != null && post["title"].toString().trim().isNotEmpty)
            ? post["title"]
            : "Community Update";

    final String content =
        (post["content"] != null && post["content"].toString().trim().isNotEmpty)
            ? post["content"]
            : "";

    final String? imageUrl =
        (post["image_url"] != null &&
                post["image_url"].toString().trim().isNotEmpty)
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
                  CommunityPostDetail(postId: post["id"].toString()),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),

              if (content.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  content.length > 100
                      ? "${content.substring(0, 100)}..."
                      : content,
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

              const SizedBox(height: 8),
              if (post["category"] != null)
                Text(
                  "Category: ${post["category"]}",
                  style:
                      TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
