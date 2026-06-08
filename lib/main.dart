import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/book_repository.dart';
import 'bloc/book_bloc.dart';
import 'views/home_screen.dart';
import 'views/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final bookRepository = BookRepository();

  // Kalıcı hafızadan giriş durumunu okuyoruz
  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(LiteraMindApp(repository: bookRepository, isLoggedIn: isLoggedIn));
}

class LiteraMindApp extends StatelessWidget {
  final BookRepository repository;
  final bool isLoggedIn;

  const LiteraMindApp({
    super.key,
    required this.repository,
    required this.isLoggedIn,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BookBloc>(
      create: (context) => BookBloc(repository),
      child: MaterialApp(
        title: 'LiteraMind',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1A237E),
            brightness: Brightness.dark,
            primary: const Color(0xFF3F51B5),
            surface: const Color(0xFF121831),
          ),
          scaffoldBackgroundColor: const Color(0xFF0A0E1A),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF121831),
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
        // Giriş yaptıysa direkt ev, yapmadıysa giriş ekranı!
        home: isLoggedIn ? const HomeScreen() : const LoginScreen(),
      ),
    );
  }
}
