import 'package:flutter/material.dart';
import 'package:mysocialapp/models/post.dart';
import 'package:mysocialapp/models/profile.dart';
import 'package:mysocialapp/screens/addPost.dart';
import 'package:mysocialapp/screens/comments.dart';
import 'package:mysocialapp/screens/home.dart';
import 'package:mysocialapp/screens/profile.dart';
import 'package:mysocialapp/services/apiservices.dart';
import 'package:mysocialapp/widgets/trendCard.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final Map<int, bool> followMap = {};
  void togglefollow(int userId) async {
    final following = await Apiservices().toggleFollow(userId);
    if (!mounted || following == null) return;
    setState(() => followMap[userId] = following);
  }

  Future<List<Post>>? futuresearch;
  late Future<List<String>> futureCats;
  late Future<List<Profile>> futureUsers;

  @override
  void initState() {
    super.initState();
    futureCats = Apiservices().getCategory();
    futureUsers = Apiservices().getSugUsers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Explore & Search")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    onSubmitted: (value) {
                      if (value.trim().isEmpty) return;
                      setState(
                        () => futuresearch = Apiservices().search(value.trim()),
                      );
                    },
                    onChanged: (value) {
                      if (value.trim().isEmpty && futuresearch != null) {
                        setState(() => futuresearch = null);
                      }
                    },
                    decoration: InputDecoration(
                      hintText: "Search posts,people, or #tags...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(
                          color: Colors.black,
                          width: 3,
                          strokeAlign: 10,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            FutureBuilder<List<String>>(
              future: futureCats,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text("No data"));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final cats = snapshot.data!;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 20,
                    children: cats.map((cat) {
                      return Container(
                        decoration: BoxDecoration(
                          border: Border.all(width: 2, color: Colors.grey),
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 17,
                            vertical: 1,
                          ),
                          child: Text(cat),
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
            SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: FutureBuilder<List<Profile>>(
                future: futureUsers, 
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text("No users: ${snapshot.error}");
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final users = snapshot.data!;
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: users.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final i = users[index];
                      final isFollowing = followMap[i.id] ?? i.isFollowing;
                      return Container(
                        width: 140,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          children: [
                            ClipOval(
                              child: Image.network(
                                i.avatarUrl,
                                width: 66,
                                height: 66,
                                fit: BoxFit.cover,
                                webHtmlElementStrategy:
                                    WebHtmlElementStrategy.prefer,
                                errorBuilder: (_, _, _) =>
                                    const Icon(Icons.person, size: 66),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              i.username,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              "@${i.username}",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.blueGrey,
                                fontSize: 13,
                              ),
                            ),
                            const Spacer(),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: isFollowing
                                      ? Colors.grey
                                      : const Color(0xFF5B4FE9),
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () => togglefollow(i.id),
                                child: Text(
                                  isFollowing ? "Following" : "Follow",
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            SizedBox(height: 20),
            Container(
              alignment: Alignment.topLeft,
              child: Text(
                "Trending Posts",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
            ),
            if (futuresearch == null)
              Trendcard()
            else
              Expanded(
                child: FutureBuilder<List<Post>>(
                  future: futuresearch,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Text("No data: ${snapshot.error}");
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    // Keep only posts that have an image
                    final trendPost = snapshot.data!;
                    if (trendPost.isEmpty) {
                      return const Center(child: Text("No results"));
                    }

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
                                builder: (context) =>
                                    CommentsPage(postid: i.id),
                              ),
                            );
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                (i.imageUrl != null && i.imageUrl!.isNotEmpty)
                                    ? Image.network(
                                        i.imageUrl!,
                                        fit: BoxFit.cover,
                                        webHtmlElementStrategy:
                                            WebHtmlElementStrategy.prefer,
                                        errorBuilder: (_, _, _) =>
                                            const Icon(Icons.broken_image),
                                      )
                                    : Container(
                                        color: Colors.deepPurple.shade50,
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                          i.caption,
                                          maxLines: 4,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                Positioned(
                                  left: 0,
                                  right: 0, // ✅ gives it a width
                                  bottom: 0,
                                  child: Container(
                                    color: Colors.black54,
                                    padding: const EdgeInsets.all(8),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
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
                                              style: const TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            const Icon(
                                              Icons.comment,
                                              color: Colors.white,
                                              size: 14,
                                            ),
                                            Text(
                                              "${i.commentsCount}",
                                              style: const TextStyle(
                                                color: Colors.white,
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
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1, // يخلي Explore هو المتحدد
        onTap: (value) {
          switch (value) {
            case 0:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomePage()),
              );
              break;
            case 1:
              break; // أنت بالفعل في Explore
            case 2:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => Addpost()),
              );
              break;
            case 3:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => ProfilePage()),
              );
          }
        },
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: "Explore"),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: "Post",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
