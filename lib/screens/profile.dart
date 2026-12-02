import 'package:flutter/material.dart';
import 'package:mysocialapp/models/post.dart';
import 'package:mysocialapp/models/profile.dart';
import 'package:mysocialapp/screens/addPost.dart';
import 'package:mysocialapp/screens/explore.dart';
import 'package:mysocialapp/screens/home.dart';
import 'package:mysocialapp/services/apiservices.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Profile>(
      future: Apiservices().getProfile(),

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text("Failed to fetch ${snapshot.error}"));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final profile = snapshot.data!;
        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "@${profile.username}",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Icon(Icons.settings),
              ],
            ),
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Image.network(
                      profile.coverUrl,
                      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 180,
                      errorBuilder: (_, _, _) => Container(
                        height: 150,
                        color: Colors.deepPurple.shade100,
                      ),
                    ),
                    Positioned(
                      bottom: -36,
                      left: 15,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(70),
                        child: Container(
                          padding: EdgeInsets.all(4.0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 40,
                            child: ClipOval(
                              child: Image.network(
                                profile.avatarUrl,
                                webHtmlElementStrategy:
                                    WebHtmlElementStrategy.prefer,
                                fit: BoxFit.cover,
                                width: 80,
                                height: 80,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                Container(
                  padding: EdgeInsets.only(top: 50, left: 20, bottom: 10),
                  alignment: Alignment.topLeft,
                  child: Row(
                    spacing: 8,
                    children: [
                      Text(
                        profile.name,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Icon(Icons.verified, color: Colors.deepPurple),
                    ],
                  ),
                ),

                Container(
                  padding: EdgeInsets.only(left: 20),
                  alignment: Alignment.topLeft,
                  child: Text(profile.bio, style: TextStyle(fontSize: 15)),
                ),

                Container(
                  padding: EdgeInsets.only(left: 20, top: 5),
                  alignment: Alignment.topLeft,
                  child: Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 15),
                      Text(
                        profile.location,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w100,
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                    alignment: Alignment.topCenter,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          spreadRadius: 2,
                          blurRadius: 0.5,
                          offset: Offset(0.5, 0.9),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          spacing: 10,
                          children: [
                            Text(
                              (profile.postsCount).toString(),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              "Posts",
                              style: TextStyle(
                                color: const Color.fromARGB(255, 133, 133, 133),
                                fontSize: 13,
                                fontWeight: FontWeight.w100,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          spacing: 10,
                          children: [
                            Text(
                              (profile.followersCount).toString(),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              "Followers",
                              style: TextStyle(
                                color: const Color.fromARGB(255, 133, 133, 133),
                                fontSize: 13,
                                fontWeight: FontWeight.w100,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          spacing: 10,
                          children: [
                            Text(
                              (profile.followingCount).toString(),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              "Following",
                              style: TextStyle(
                                color: const Color.fromARGB(255, 133, 133, 133),
                                fontSize: 13,
                                fontWeight: FontWeight.w100,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                FutureBuilder(
                  future: Apiservices().getUserPosts(profile.id),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(child: Text("No data"));
                    }
                    if (!snapshot.hasData) {
                      return Center(child: CircularProgressIndicator());
                    }
                    final posts = snapshot.data!;
                    return Column(
                      children: [
                        TabBar(
                          controller: _tabController,
                          tabs: const [
                            Tab(text: "Posts", icon: Icon(Icons.grid_on)),
                            Tab(
                              text: "Saved",
                              icon: Icon(Icons.bookmark_border),
                            ),
                          ],
                        ),

                        GestureDetector(
                          child: SizedBox(
                            height: 400,
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: GridView.builder(
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 3,
                                          crossAxisSpacing: 5,
                                          mainAxisSpacing: 5,
                                          childAspectRatio: 1,
                                        ),
                                    itemCount: posts.length,
                                    itemBuilder: (context, index) {
                                      final i = posts[index];
                                      return ClipRRect(
                                        borderRadius: BorderRadius.circular(20),
                                        child: Image.network(
                                          width: 100,
                                          height: 100,
                                          i.imageUrl ?? "",
                                          webHtmlElementStrategy:
                                              WebHtmlElementStrategy.prefer,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                          
                                FutureBuilder<List<Post>>(
                                  future: Apiservices().getBookedPost(),
                                  builder: (context, snapshot) {
                                    if (snapshot.hasError) {
                                      return Center(child: Text("No data"));
                                    }
                                    if (!snapshot.hasData) {
                                      return Center(
                                        child: CircularProgressIndicator(),
                                      );
                                    }
                                    final postbook = snapshot.data!;
                          
                                    return Expanded(
                                      child: GridView.builder(
                                        itemCount: postbook.length,
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 3,
                                              crossAxisSpacing: 5,
                                              mainAxisSpacing: 5,
                                            ),
                                        itemBuilder: (context, index) {
                                          final i = posts[index];
                                          return ClipRRect(
                                            borderRadius: BorderRadius.circular(20),
                                            child: Image.network(
                                              width: 100,
                                              height: 100,
                                              i.imageUrl ?? "",
                                              webHtmlElementStrategy:
                                                  WebHtmlElementStrategy.prefer,
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          bottomNavigationBar: BottomNavigationBar(
            currentIndex: 3,
            onTap: (value) {
              switch (value) {
                case 0:
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => HomePage()),
                  );
                  break;
                case 1:
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => ExplorePage()),
                  );
                  break;
                case 2:
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => Addpost()),
                  );
                  break;
                case 3:
                  break;
              }
            },
            type: BottomNavigationBarType.fixed,
            items: [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
              BottomNavigationBarItem(
                icon: Icon(Icons.explore),
                label: "Explore",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.add_circle_outline),
                label: "Post",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: "Profile",
              ),
            ],
          ),
        );
      },
    );
  }
}
