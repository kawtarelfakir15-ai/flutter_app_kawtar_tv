import 'dart:convert';


import 'package:http/http.dart' as http;


import '../models/movie.dart';

class ApiService {

  static const String baseUrl = "https://api.themoviedb.org/3";

  static const String apiKey = "cd80b992d8716b5cfc96efe94c94a400";

  Future<List<Movie>> getPopularMovies({int page = 1}) async {
    final response = await http.get(
      Uri.parse(
        "$baseUrl/movie/popular?api_key=$apiKey&language=fr-FR&page=$page",
      ),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body)['results'];
      return data.map((json) => Movie.fromJson(json)).toList();
    }
    else {
      throw Exception("Erreur de chargement des films: ${response.statusCode}");
    }
  }
}