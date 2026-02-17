import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ZanyengoPostDetail extends StatefulWidget {
  final String postId;
  const ZanyengoPostDetail({super.key, required this.postId});

  @override
  State<ZanyengoPostDetail> createState() => _ZanyengoPostDetailState();
}

class _ZanyengoPostDetailState extends State<ZanyengoPostDetail> {
  Map post = {};
  bool isLoading = true;

  final String apiBaseUrl = "http://127.0.0.1:8000";

  @override
  void initState() {
    super.initState();
    fetchPost();
  }

  Future<void> fetchPost() async {
    try {
      final res =
          await http.get(Uri.parse("$apiBaseUrl/posts/${widget.postId}"));
      if (res.statusCode == 200 && mounted) {
        setState(() {
          post = json.decode(res.body);
          isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String title =
        (post["title"] != null && post["title"].toString().trim().isNotEmpty)
            ? post["title"]
            : "Zanyengo Update";

    final String content =
        (post["content"] != null &&
                post["content"].toString().trim().isNotEmpty)
            ? post["content"]
            : "";

    final String? imageUrl =
        (post["image_url"] != null &&
                post["image_url"].toString().trim().isNotEmpty)
            ? post["image_url"]
            : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Zanyengo Post",
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.green.shade800,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),

                  if (imageUrl != null) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        imageUrl,
                        errorBuilder: (_, __, ___) =>
                            const SizedBox(),
                      ),
                    ),
                  ],

                  if (content.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      content,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],

                  const SizedBox(height: 16),

                  if (post["category"] != null)
                    Text(
                      "Category: ${post["category"]}",
                      style: const TextStyle(color: Colors.grey),
                    ),

                  if (post["district"] != null)
                    Text(
                      "District: ${post["district"]}",
                      style: const TextStyle(color: Colors.grey),
                    ),
                ],
              ),
            ),
    );
  }
}
