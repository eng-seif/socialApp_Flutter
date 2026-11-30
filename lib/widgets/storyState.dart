import 'package:flutter/material.dart';
import 'package:mysocialapp/models/stories.dart';
import 'package:mysocialapp/screens/storydetails.dart';
import 'package:mysocialapp/services/apiservices.dart';
import 'package:mysocialapp/widgets/myStoryAdd.dart';

class Storystate extends StatefulWidget {
  const Storystate({super.key});

  @override
  State<Storystate> createState() => _StorystateState();
}

class _StorystateState extends State<Storystate> {

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Stories>>(
        future: Apiservices().GetStories(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const CircularProgressIndicator();
          }
          if (snapshot.hasError) {
            return Center(
              child: Text("Unable to load stories: ${snapshot.error}"),
            );
          }
      
          final stories = snapshot.data;
          if (stories == null || stories.isEmpty) {
            return const Center(child: Text("No stories yet"));
          }
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: stories.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Mystoryadd();
              }
              final story = stories[index - 1];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Storydetails(storyId: story.id),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.purple, Colors.blue],
                            begin: Alignment.bottomLeft,
                            end: Alignment.topRight,
                          ),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: ClipOval(
                            child: Image.network(
                              story.userAvatarUrl,
                              fit: BoxFit.cover,
                              webHtmlElementStrategy:
                                  WebHtmlElementStrategy.prefer,
                            ),
                          ),
                        ),
                      ),
                      Text(story.username),
                    ],
                  ),
                ),
              );
              
            },
          );
        },
      );
  }
}
