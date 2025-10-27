import "package:flutter/material.dart";
import "package:materioteca/screen/login.dart";
import "package:materioteca/screen/home_page.dart"; // Asegúrate de tener este archivo

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Esta es la versión simple sin Provider
    return MaterialApp(
      title: "Materioteca",
      debugShowCheckedModeBanner: false, // Desactiva el banner DEBUG
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: "/login",
      routes: {
        "/login": (context) => const LoginScreen(),
        "/home": (context) => const HomePage(),
      },
    );

    // ----------------------------
    // Si luego quieres habilitar Provider, reemplaza lo anterior por esto:
    /*
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VersionProvider()),
      ],
      child: MaterialApp(
        title: "Materioteca",
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        initialRoute: "/login",
        routes: {
          "/login": (context) => const LoginScreen(),
          "/home": (context) => const HomePage(),
        },
      ),
    );
    */
  }
}
