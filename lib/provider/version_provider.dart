import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:materioteca/global.dart';
import 'package:http/http.dart' as http;

class VersionProvider extends ChangeNotifier {
  Future<Map<String, dynamic>> obtenerVersionApp() async {
    try {
      final url = Uri.parse("$urlG/WsGeneralesApp/api/VersionesApp");
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"Nombre": "APP_CONDICIONES_CMI"}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Error al obtener la versión");
      }
    } catch (e) {
      throw Exception("Error de conexión: $e");
    }
  }
}