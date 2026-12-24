import 'dart:convert';
import 'user_model.dart';
import 'package:http/http.dart' as http;

class HttpController {
  static final String _baseURL = "https://6b0e70c69c7de9cee40636a0.mockapi.io/halo/";

  static Future<void> createUser(String title, String description) async {
    final response = await http.post(
    Uri.parse("${_baseURL}user"),
    headers: {"Content-Type" : "application/json"},
    body:jsonEncode({"title": title, "description" : description}),

    );
      if(response.statusCode != 201 ){
        throw Exception("Gagal membuat data");
      }
  }

  static Future<List<User_model>> getUsers() async{
    final response = await http.get(
      Uri.parse("${_baseURL}user") 
      
      );
    
    if(response.statusCode == 200) {

      List <dynamic> data = jsonDecode(response.body);
      List <User_model> listUser = data.map(
        (user) => User_model.fromJson(user)).toList();

        return listUser;

    }else{
      throw Exception("Datanya gagal di ambil mas");
    }

  }

  static Future<void> updateUser(User_model user) async {
    final response = await http.put(
       Uri.parse("${_baseURL}user/${user.id}"),
      headers: {'Content-Type': "application/json"},
      body: jsonEncode(user.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception("Gagal mengupdate data");
    }
  }

    static Future<void> deleteUser(String id) async {
    final response = await http.delete(
      Uri.parse("${_baseURL}user/$id"),
    );
    if (response.statusCode != 200) {
      throw Exception("Gagal menghapus data");
    }
  }


}