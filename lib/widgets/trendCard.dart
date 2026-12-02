import 'package:flutter/material.dart';
import 'package:mysocialapp/models/post.dart';
import 'package:mysocialapp/screens/comments.dart';
import 'package:mysocialapp/services/apiservices.dart';

class Trendcard extends StatefulWidget {
  const Trendcard({super.key});

  @override
  State<Trendcard> createState() => _TrendcardState();
}

class _TrendcardState extends State<Trendcard> {
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: FutureBuilder<List<Post>>(
        future: Apiservices().getPosts(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text("No data: ${snapshot.error}");
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // Keep only posts that have an image
          final trendPost = snapshot.data!
              .where((p) => p.imageUrl != null && p.imageUrl!.isNotEmpty)
              .toList();

          return GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 5,
              crossAxisSpacing: 5,
              childAspectRatio: 1,
            ),
            itemCount: trendPost.length,
            itemBuilder: (context, index) {
              final i = trendPost[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CommentsPage(postid: i.id),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        i.imageUrl!,
                        fit: BoxFit.cover,
                        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.broken_image),
                      ),
                      Positioned(
                        left: 0,
                        right: 0, // ✅ gives it a width
                        bottom: 0,
                        child: Container(
                          color: Colors.black54,
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "@${i.authorUsername}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                spacing: 4,
                                children: [
                                  const Icon(
                                    Icons.favorite,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  Text(
                                    "${i.likesCount}",
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.comment,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  Text(
                                    "${i.commentsCount}",
                                    style: const TextStyle(color: Colors.white),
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
            },
          );
        },
      ),
    );
  }
}
