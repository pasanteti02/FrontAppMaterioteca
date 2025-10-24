import "package:flutter/material.dart";
/* import "package:provider/provider.dart";
import "package:materioteca/provider/version_provider.dart"; */
import "package:materioteca/screen/login.dart";

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Materioteca",
      debugShowCheckedModeBanner: false, // 👈 Desactiva la etiqueta DEBUG
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: "/login",
      routes: {
        "/login": (context) => const LoginScreen(),
        /* "/home": (context) => const HomeScreen() */
      },
    );

    /* 
    // Si luego quieres habilitar Provider, reemplaza lo anterior por esto:
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VersionProvider()),
      ],
      child: MaterialApp(
        title: "Materioteca",
        debugShowCheckedModeBanner: false, // También aquí si usas Provider
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        initialRoute: "/login",
        routes: {
          "/login": (context) => const LoginScreen(),
          // "/home": (context) => const HomeScreen(),
        },
      ),
    );
    */
  }
}
