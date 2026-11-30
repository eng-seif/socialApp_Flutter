import 'package:flutter/material.dart';
import 'package:mysocialapp/screens/addStory.dart';

class Mystoryadd extends StatefulWidget {
  const Mystoryadd({super.key});

  @override
  State<Mystoryadd> createState() => _MystoryaddState();
}

class _MystoryaddState extends State<Mystoryadd> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => Addstory()),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            Stack(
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
                      child: ClipOval(child: Icon(Icons.person, size: 50)),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.all(2.0),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple,
                      borderRadius: BorderRadius.circular(70),
                    ),
                    child: Icon(Icons.add, color: Colors.white, size: 17),
                  ),
                ),
              ],
            ),
            Text("My Story"),
          ],
        ),
      ),
    );
  }
}
