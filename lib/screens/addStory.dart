import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mysocialapp/screens/home.dart';
import 'package:mysocialapp/services/apiservices.dart';
import 'package:mysocialapp/widgets/imagePicker.dart';

class Addstory extends StatefulWidget {
  const Addstory({super.key});

  @override
  State<Addstory> createState() => _AddstoryState();
}

class _AddstoryState extends State<Addstory> {
  final _captioncontroller = TextEditingController();
  XFile? selectedFile;

  void on_AddStory() async {
    final img = selectedFile;
    if (img == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Img failed to uploud"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    bool succses = await Apiservices().AddStory(
      _captioncontroller.text.trim(),
      img,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: succses ? Text("Story Added") : Text("failed to add"),
        backgroundColor: succses ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Create Story", style: TextStyle(fontWeight: FontWeight.bold)),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.deepPurpleAccent,
              ),
              onPressed: on_AddStory,
              child: Text("Publish"),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.person, size: 40),
              title: Text(
                "My Story",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Align(
                alignment: AlignmentGeometry.centerLeft,
                heightFactor: 1,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: const Color.fromARGB(255, 212, 199, 252),
                  ),
                  child: Text(
                    " Public . Everyone ",
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.deepPurpleAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(10.0),
              child: TextField(
                controller: _captioncontroller,
                maxLines: 5,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "What's on your mind? Add #hashtags...",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            SizedBox(height: 20),
            Container(
              padding: EdgeInsets.all(8.0),
              alignment: Alignment.topLeft,
              child: Text(
                "Categroy",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 10),

            Container(
              padding: EdgeInsets.all(8.0),
              alignment: Alignment.topLeft,
              child: PickImage(onPicked: (value) => selectedFile = value),
            ),

            Container(
              padding: EdgeInsets.all(8.0),
              alignment: Alignment.topLeft,
              child: Text(
                "Tags",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
