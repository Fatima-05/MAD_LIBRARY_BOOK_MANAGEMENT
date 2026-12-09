import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'book.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'add_book_screen.dart';
import 'details_screen.dart';
import 'edit_screen.dart';
import 'about_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Library Book Manager',
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/add': (context) => const AddBookScreen(),
        '/details': (context) => DetailsScreen(
            book: ModalRoute.of(context)!.settings.arguments as Book),
        '/edit': (context) => EditScreen(
            book: ModalRoute.of(context)!.settings.arguments as Book),
        '/about': (context) => const AboutScreen(),
      },
    );
  }
}