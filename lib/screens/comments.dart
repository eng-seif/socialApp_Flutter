import 'package:flutter/material.dart';
import 'package:mysocialapp/models/comments.dart';
import 'package:mysocialapp/services/apiservices.dart';

class CommentsPage extends StatefulWidget {
  final int postid;

  const CommentsPage({super.key, required this.postid});

  @override
  State<CommentsPage> createState() => _CommentsPageState();
}

class _CommentsPageState extends State<CommentsPage> {
  final _contentcontroller = TextEditingController();
  void on_AddComment() async {
    bool success = await Apiservices().addComment(
      _contentcontroller.text.trim(),
      widget.postid,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: success ? Text("comment added") : Text("failed to add"),
        backgroundColor: success ? Colors.grey : Colors.grey,
      ),
    );

    success
        ? Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  CommentsPage(postid: widget.postid  ),
            ),
          )
        : "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white, title: Text("Comments")),
      body: FutureBuilder(
        future: Apiservices().getSinglePost(widget.postid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("No data"));
          }
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }
          final postdetail = snapshot.data!;

          return Column(
            children: [
              Container(
                color: Colors.white,
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(50),
                    child: Image.network(
                      postdetail.authorAvatarUrl,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                  title: Text(postdetail.authorName),
                  subtitle: Text(postdetail.caption),
                ),
              ),

              Expanded(
                child: FutureBuilder<List<Comment>>(
                  future: Apiservices().getComments(widget.postid),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(child: Text("No data"));
                    }
                    if (!snapshot.hasData) {
                      return Center(child: CircularProgressIndicator());
                    }
                    final comments = snapshot.data!;
                    return ListView.builder(
                      itemCount: comments.length,
                      itemBuilder: (context, index) {
                        final i = comments[index];
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: Image.network(
                                i.authorAvatarUrl,
                                width: 50,
                                height: 50,
                              ),
                            ),

                            Container(
                              margin: EdgeInsets.all(15.0),
                              width: 300,
                              height: 75,
                              padding: EdgeInsets.all(15.0),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    offset: Offset(0.5, 0.9),
                                    spreadRadius: 2,
                                    blurRadius: 5,
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    spacing: 8,
                                    children: [
                                      Text(i.authorName),
                                      Text(
                                        (i.createdAt).toString().split(' ')[0],
                                      ),
                                    ],
                                  ),
                                  Container(
                                    alignment: Alignment.topLeft,
                                    child: Text(i.content),
                                  ),
                                ],
                              ),
                            ),

                            Column(
                              children: [
                                Icon(Icons.favorite_border),
                                Text((i.likesCount).toString()),
                              ],
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
              Container(
                padding: EdgeInsets.all(10),
                width: double.infinity,
                height: 75,
                alignment: Alignment.bottomCenter,
                child: Row(
                  spacing: 8,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadiusGeometry.circular(50),
                      child: Image.network(
                        width: 50,
                        height: 50,
                        postdetail.authorAvatarUrl,
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _contentcontroller,
                        decoration: InputDecoration(
                          hintText: "Write a comment...",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(
                              color: Colors.black,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        fixedSize: Size(50, 50),
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: on_AddComment,
                      child: Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
