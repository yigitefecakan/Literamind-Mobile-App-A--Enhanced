import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Hafıza yönetimi için ekledik
import '../bloc/book_bloc.dart';
import '../bloc/book_event.dart';
import '../bloc/book_state.dart';
import 'book_detail_screen.dart';
import 'library_screen.dart';
import 'statistics_screen.dart';
import 'login_screen.dart'; // Çıkış yapınca yönlendirmek için ekledik

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFF0A0E1A,
      ), // Uygulamanın derin gece mavisi teması
      appBar: AppBar(
        title: const Text('LiteraMind Explorer'),
        centerTitle: true,
        actions: [
          // Hesaptan Çıkış Yapma Butonu
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: 'Sign Out',
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool(
                'isLoggedIn',
                false,
              ); // Giriş kilidini kapatıyoruz
              await prefs.remove('username'); // Kullanıcı adını siliyoruz

              if (mounted) {
                // Arkadaki tüm navigasyon geçmişini patlatıp giriş ekranına dönüyoruz
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            // MODİFİYE: İstatistik paneline yumuşak geçiş animasyonuyla uçuyoruz
            onPressed: () => Navigator.push(
              context,
              _createAnimatedRoute(const StatisticsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.local_library_rounded),
            // MODİFİYE: Kütüphaneye yumuşak geçiş animasyonuyla uçuyoruz
            onPressed: () => Navigator.push(
              context,
              _createAnimatedRoute(const LibraryScreen()),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Modifiyeli Modern Arama Çubuğu
            TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search books by title, author...',
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Colors.grey,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFFFFD700),
                  ),
                  onPressed: () {
                    if (_searchController.text.isNotEmpty) {
                      context.read<BookBloc>().add(
                        SearchBooksCalled(_searchController.text),
                      );
                    }
                  },
                ),
                filled: true,
                fillColor: const Color(0xFF121831), // Kartlarla uyumlu iç renk
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.0),
                  borderSide: const BorderSide(color: Colors.white12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16.0),
                  borderSide: const BorderSide(
                    color: Color(0xFFFFD700),
                    width: 1.5,
                  ), // Odaklanınca altın sarısı parlayacak
                ),
              ),
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  context.read<BookBloc>().add(SearchBooksCalled(value));
                }
              },
            ),
            const SizedBox(height: 20),

            // Sonuç Listesi Alanı
            Expanded(
              child: BlocBuilder<BookBloc, BookState>(
                builder: (context, state) {
                  if (state is BookLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFFFD700),
                      ),
                    );
                  } else if (state is BookSearchSuccess) {
                    return ListView.builder(
                      itemCount: state.books.length,
                      itemBuilder: (context, index) {
                        final book = state.books[index];

                        // Modifiyeli Kitap Kartı Tasarımı
                        return Card(
                          color: const Color(
                            0xFF121831,
                          ), // Standart beyaz yerine şık gece mavisi kart
                          margin: const EdgeInsets.symmetric(vertical: 6.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.0),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(10.0),
                            // MODİFİYE: Kitap kapağına süzülerek uçma efekti (Hero) verdik
                            leading: book.thumbnailUrl != null
                                ? Hero(
                                    tag: 'book-cover-${book.id}',
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8.0),
                                      child: Image.network(
                                        book.thumbnailUrl!,
                                        width: 50,
                                        height: 75,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  )
                                : Container(
                                    width: 50,
                                    height: 75,
                                    decoration: const BoxDecoration(
                                      color: Colors.white10,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(8),
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.book_rounded,
                                      size: 30,
                                      color: Colors.grey,
                                    ),
                                  ),
                            title: Text(
                              book.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                book.authors,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.grey,
                            ),
                            onTap: () {
                              // MODİFİYE: Detay ekranına geçerken hem Hero hem Slide/Fade geçişi birlikte çalışacak
                              Navigator.push(
                                context,
                                _createAnimatedRoute(
                                  BookDetailScreen(book: book),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  } else if (state is BookFailure) {
                    return Center(
                      child: Text(
                        state.errorMessage,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  // Karşılama Ekranı (İlk Açılış)
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.auto_stories_rounded,
                          size: 80,
                          color: Color(0xFFFFD700),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Discover Masterpieces Without Spoilers',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // MODİFİYE: Sayfaları sağdan sola yumuşakça kaydıran mühendislik rotası
  Route _createAnimatedRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0); // Sağ kenardan başlar
        const end = Offset.zero; // Ekrana tam oturur
        const curve = Curves.easeInOutCubic; // Akıcı ivmelenme eğrisi

        var tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);

        return SlideTransition(
          position: offsetAnimation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      transitionDuration: const Duration(
        milliseconds: 350,
      ), // Geçiş süresi (0.35 saniye)
    );
  }
}
