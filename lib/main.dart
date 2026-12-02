import 'package:flutter/material.dart';
import 'package:mysocialapp/screens/home.dart';


void main() {
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

/** 
 * 
 * 
 * 
 * 3. http://localhost:5176/api/Explore/search
 * 4. http://localhost:5176/api/posts/30/Comments/22/like

*/