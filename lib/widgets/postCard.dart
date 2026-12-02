import 'package:flutter/material.dart';
import 'package:mysocialapp/models/post.dart';
import 'package:mysocialapp/screens/comments.dart';
import 'package:mysocialapp/services/apiservices.dart';

class PostCard extends StatefulWidget {
  const PostCard({super.key});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  final Map<int, bool> likedMap = {};
  final Map<int, int> countMap = {};
  final Map<int, bool> bookmarkMap = {};

  Future<void> toggleLike(Post post) async {
    final wasLiked = likedMap[post.id] ?? post.isLiked;
    final liked = await Apiservices().toggleLike(post.id);
    if (!mounted || liked == null) return;

    setState(() {
      var count = countMap[post.id] ?? post.likesCount;
      if (liked != wasLiked) count += liked ? 1 : -1;
      likedMap[post.id] = liked;
      countMap[post.id] = count;
    });
  }

  Future<void> toggleBookmark(Post post) async {
    final bookmarked = await Apiservices().toggleBookmark(post.id);
    if (!mounted || bookmarked == null) return;

    setState(() => bookmarkMap[post.id] = bookmarked);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Post>>(
      future: Apiservices().getPosts(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text("Error happned while get posts");
        }
        final posts = snapshot.data ?? [];
        return ListView.builder(
          itemCount: posts.length,
          itemBuilder: (context, index) {
            final i = posts[index];
            final isLiked = likedMap[i.id] ?? i.isLiked;
            final isBooked = bookmarkMap[i.id] ?? i.isBookmarked;

            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                width: double.infinity,
                height: 520,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: Image.network(
                            i.authorAvatarUrl,
                            webHtmlElementStrategy:
                                WebHtmlElementStrategy.prefer,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(
                          i.authorName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        subtitle: Text("@${i.authorUsername} . ${i.location}"),
                        trailing: Container(
                          padding: EdgeInsets.all(5.0),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: const Color.fromARGB(255, 238, 211, 250),
                          ),
                          child: Text(
                            i.category,
                            style: TextStyle(color: Colors.deepPurpleAccent),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(i.caption),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ClipRRect(
                          borderRadius: BorderRadiusGeometry.circular(20),
                          child: Image.network(
                            i.imageUrl ?? "",
                            width: double.infinity,
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Row(
                                  spacing: 5,
                                  children: [
                                    IconButton(
                                      onPressed: () => toggleLike(i),
                                      icon: isLiked
                                          ? Icon(Icons.favorite)
                                          : Icon(Icons.favorite_border),
                                      color: isLiked ? Colors.red : null,
                                    ),
                                    Text("${countMap[i.id] ?? i.likesCount}"),
                                  ],
                                ),
                                SizedBox(width: 20),
                                Row(
                                  spacing: 5,
                                  children: [
                                    IconButton(
                                      onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              CommentsPage(postid: i.id),
                                        ),
                                      ),
                                      icon: Icon(Icons.messenger_outline),
                                    ),
                                    Text((i.commentsCount).toString()),
                                  ],
                                ),
                                SizedBox(width: 20),

                                Row(
                                  spacing: 5,
                                  children: [
                                    Icon(Icons.share_sharp),
                                    Text("Share"),
                                  ],
                                ),
                              ],
                            ),

                            IconButton(
                              onPressed: () => toggleBookmark(i),
                              icon: Icon(
                                isBooked
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                color: isBooked ? Colors.deepPurple : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
