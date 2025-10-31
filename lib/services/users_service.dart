import 'dart:convert';
import 'package:http/http.dart' as http;
import '../global.dart';


class UserDto {
  final String usuarioCode;
  UserDto({required this.usuarioCode});

  factory UserDto.fromJson(Map<String, dynamic> j) =>
      UserDto(usuarioCode: (j['UsuarioCode'] ?? '').toString());

  Map<String, dynamic> toJson() => {'UsuarioCode': usuarioCode};
}

class UsersService {
  final String base = "$urlService/ServiceMaterioteca/api/users";

  Future<List<UserDto>> getAll() async {
    final r = await http.get(Uri.parse(base));
    if (r.statusCode != 200) {
      throw Exception("Error ${r.statusCode} al listar usuarios");
    }
    final List data = jsonDecode(r.body) as List;
    return data.map((e) => UserDto.fromJson(e)).toList();
  }

  Future<UserDto?> getByCode(String code) async {
    final r = await http.get(Uri.parse("$base/${Uri.encodeComponent(code)}"));
    if (r.statusCode == 404) return null;
    if (r.statusCode != 200) {
      throw Exception("Error ${r.statusCode} al obtener usuario");
    }
    return UserDto.fromJson(jsonDecode(r.body));
  }

  Future<UserDto> create(String code) async {
    final r = await http.post(
      Uri.parse(base),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"UsuarioCode": code}),
    );
    if (r.statusCode == 201) {
      return UserDto.fromJson(jsonDecode(r.body));
    }
    if (r.statusCode == 409) {
      throw Exception("El UsuarioCode ya existe.");
    }
    throw Exception("Error ${r.statusCode} al crear usuario");
  }

  Future<void> rename(String oldCode, String newCode) async {
    final r = await http.put(
      Uri.parse("$base/${Uri.encodeComponent(oldCode)}"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"UsuarioCode": newCode}),
    );
    if (r.statusCode == 200) return;
    if (r.statusCode == 404) throw Exception("El código $oldCode no existe.");
    if (r.statusCode == 409) throw Exception("El nuevo UsuarioCode ya existe.");
    throw Exception("Error ${r.statusCode} al renombrar usuario");
  }

  Future<void> delete(String code) async {
    final r = await http.delete(Uri.parse("$base/${Uri.encodeComponent(code)}"));
    if (r.statusCode == 200) return;
    if (r.statusCode == 404) throw Exception("El código $code no existe.");
    throw Exception("Error ${r.statusCode} al eliminar usuario");
  }
}
