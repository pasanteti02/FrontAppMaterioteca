import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '/global.dart';
import 'home_page.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final TextEditingController txtUsuario = TextEditingController();
  final TextEditingController txtContrasena = TextEditingController();
  bool iconoContrasena = true;
  bool cargando = false;

  Future<bool> _esAdmin(String userCode) async {
    try {
      // GET http://10.11.0.14:8090/ServiceMaterioteca/api/users/{userCode}
      final uri = Uri.parse(
          "$urlG/ServiceMaterioteca/api/users/${Uri.encodeComponent(userCode)}");
      final r = await http.get(uri);

      if (r.statusCode == 200) return true;   // existe en tabla => admin
      if (r.statusCode == 404) return false;  // no existe => solo lectura

      // Cualquier otro código lo tratamos como solo lectura, mostrando aviso:
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "No se pudo verificar permisos (HTTP ${r.statusCode}). Entrando como solo lectura.",
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return false;
    } catch (e) {
      // Falla de red: solo lectura
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("No se pudo verificar permisos: $e. Solo lectura."),
          backgroundColor: Colors.orange,
        ),
      );
      return false;
    }
  }

  Future<void> login() async {
    final usuario = txtUsuario.text.trim();
    final clave = txtContrasena.text;

    if (usuario.isEmpty || clave.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Ingresa usuario y contraseña."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => cargando = true);

    try {
      final url = Uri.parse("$urlG/WsCondicionesCIC/api/Login");

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"Usuario": usuario, "Clave": clave}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["Detalle"] == "CORRECTO") {
          // 1) Guardar código global (como pediste)
          numeroPersonalGlobal = usuario;

          // 2) Verificar si es admin contra la API /users/{usuario}
          final canEdit = await _esAdmin(usuario);

          if (!mounted) return;
          // 3) Navegar pasando el permiso a HomePage
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => HomePage(
                canEdit: canEdit,
                userCode: usuario,
              ),
            ),
          );
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                (data["Detalle"] ?? "Credenciales incorrectas").toString(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Error ${response.statusCode}: no se pudo iniciar sesión.",
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error de conexión. Intente nuevamente."),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Imagen de fondo
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/fondo.jpg"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Degradado
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withOpacity(0.5),
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.5),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Card central
          Center(
            child: SingleChildScrollView(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24.0),
                padding: const EdgeInsets.all(28.0),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20.0),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Materioteca",
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Gestión de materiales y especificaciones",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                    const SizedBox(height: 30),

                    // Usuario
                    _buildTextField(
                      controller: txtUsuario,
                      label: "Usuario",
                      icon: Icons.person,
                      obscure: false,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    // Contraseña
                    _buildTextField(
                      controller: txtContrasena,
                      label: "Contraseña",
                      icon: Icons.lock,
                      obscure: iconoContrasena,
                      toggleObscure: () => setState(() {
                        iconoContrasena = !iconoContrasena;
                      }),
                    ),
                    const SizedBox(height: 30),

                    cargando
                        ? const CircularProgressIndicator(color: Colors.white)
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueAccent,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16.0,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                elevation: 8,
                              ),
                              child: const Text(
                                "Ingresar",
                                style: TextStyle(
                                  fontSize: 18.0,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
    VoidCallback? toggleObscure,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      obscureText: obscure,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: Colors.white70),
        suffixIcon: toggleObscure != null
            ? IconButton(
                icon: Icon(
                  obscure ? Icons.visibility : Icons.visibility_off,
                  color: Colors.white70,
                ),
                onPressed: toggleObscure,
              )
            : null,
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white38),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
