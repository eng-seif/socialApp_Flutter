import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:mysocialapp/models/post.dart';
import 'package:mysocialapp/models/profile.dart';
import 'package:mysocialapp/models/stories.dart';

class Apiservices {
  static const String baseurl = "http://192.168.1.6:5176/api";

  static Future<bool> Login(String emailOrUsername, String password) async {
    try {
      final response = await http.post(
        Uri.parse("$baseurl/Auth/login"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'emailOrUsername': emailOrUsername,
          'password': password,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> Register(
    String name,
    String username,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse("$baseurl/Auth/register"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'username': username,
        'email': email,
        'password': password,
      }),
    );
    return response.statusCode == 200;
  }

  Future<List<Stories>> GetStories() async {
    final response = await http.get(
      Uri.parse("$baseurl/Stories"),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((e) => Stories.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Failed to load stories: ${response.statusCode}');
    }
  }

  Future<Stories> getSingleStory(int id) async {
    final response = await http.get(
      Uri.parse("$baseurl/Stories/$id"),
      headers: {"Content-Type": "appliaction/json"},
    );
    if (response.statusCode == 200) {
      return Stories.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      throw Exception("failed");
    }
  }

  Future<List<Post>> getPosts() async {
    final response = await http.get(
      Uri.parse("$baseurl/Posts"),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception("Failed");
    }
  }

  Future<String> uploadImage(XFile file) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse("$baseurl/Posts/upload"),
    );

    request.files.add(
      http.MultipartFile.fromBytes(
        'image',
        await file.readAsBytes(),
        filename: file.name,
      ),
    );

    final response = await http.Response.fromStream(await request.send());

    if (response.statusCode == 200) {
      return jsonDecode(response.body)['imageUrl'] as String;
    }
    throw Exception("Upload failed: ${response.statusCode} ${response.body}");
  }

  Future<bool> AddPost(
    String caption,
    XFile imagefile,
    String location,
    String category,
    List<String> tags,
  ) async {
    try {
      final imageurl = await uploadImage(imagefile);
      final response = await http.post(
        Uri.parse("$baseurl/Posts"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          'caption': caption,
          'imageUrl': imageurl,
          'location': location,
          'category': category,
          'tags': tags,
        }),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<bool> AddStory(String caption, XFile imgFile) async {
    try {
      final imgurl = await uploadImage(imgFile);
      final response = await http.post(
        Uri.parse("$baseurl/Stories"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'caption': caption, 'imageUrl': imgurl}),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<Profile> getProfile() async {
    final response = await http.get(
      Uri.parse("$baseurl/Profile"),
      headers: {'Content-Type': 'application/json'},
    );
    if (response.statusCode == 200) {
      return Profile.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      throw Exception("failed");
    }
  }
}
