import "package:flutter/material.dart";
import "package:materioteca/screen/login.dart";
// Puedes dejar el import del home si lo necesitas en otro lado, pero no es necesario aquí
// import "package:materioteca/screen/home_page.dart";

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Materioteca",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: "/login",
      routes: {
        "/login": (context) => const LoginScreen(),
        // IMPORTANTe: NO declares "/home" aquí, porque requiere argumentos
      },
    );
  }
}
