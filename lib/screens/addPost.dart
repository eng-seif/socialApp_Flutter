
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mysocialapp/screens/explore.dart';
import 'package:mysocialapp/screens/home.dart';
import 'package:mysocialapp/screens/profile.dart';
import 'package:mysocialapp/services/apiservices.dart';
import 'package:mysocialapp/widgets/imagePicker.dart';

class Addpost extends StatefulWidget {
  const Addpost({super.key});

  @override
  State<Addpost> createState() => _AddpostState();
}

class _AddpostState extends State<Addpost> {
  static const _categories = [
    'Design',
    'Tech',
    'Travel',
    'Photography',
    'General',
  ];
  String _selectedCategory = 'Design';
  final _captioncontroller = TextEditingController();
  final _locationcontroller = TextEditingController();
  final tagController = TextEditingController();
  final List<String> postTags = [];
  XFile? selectedFile;

  void on_AddPost() async {
    final image = selectedFile;
    if (image == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select an image")));
      return;
    }

    bool succses = await Apiservices().AddPost(
      _captioncontroller.text.trim(),
      image,
      _locationcontroller.text.trim(),
      _selectedCategory,
      postTags,
    );
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: succses ? Text("Post Added") : Text("failed to add"),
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
            Text("Create Post", style: TextStyle(fontWeight: FontWeight.bold)),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.deepPurpleAccent,
              ),
              onPressed: on_AddPost,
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
                "My Post",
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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((cat) {
                final selected = cat == _selectedCategory;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  selectedColor: const Color.fromARGB(255, 216, 201, 255),
                  labelStyle: TextStyle(
                    color: selected ? Colors.deepPurpleAccent : Colors.black,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              }).toList(),
            ),
            SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _locationcontroller,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.location_on_outlined),
                  filled: true,
                  fillColor: Colors.white,
                  hintText: "Add Location (e.g., Cairo, Egypt)",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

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

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: tagController,
                onSubmitted: (value) {
                  final tag = value.trim().replaceAll('#', '');
                  if (tag.isEmpty || postTags.contains(tag)) return;
                  setState(() => postTags.add(tag));
                  tagController.clear();
                },
                decoration: InputDecoration(
                  hintText: "Add a tag and press Enter",
                  prefixIcon: const Icon(Icons.tag),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: postTags.map((tag) {
                return Chip(
                  label: Text("#$tag"),
                  backgroundColor: Colors.purple.shade50,
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                  onDeleted: () => setState(() => postTags.remove(tag)),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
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
              break;
            case 3:
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => ProfilePage()),
              );
              break;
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
