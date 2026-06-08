import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/book_bloc.dart';
import '../bloc/book_state.dart';
import '../bloc/book_event.dart';
import '../models/book_model.dart';
import 'book_detail_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  @override
  void initState() {
    super.initState();
    // Ekran açılır açılmaz yerel SQLite kütüphanesini yüklemesi için BLoC'u tetikliyoruz
    context.read<BookBloc>().add(LoadLibraryCalled());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFF0A0E1A,
      ), // Ana gece mavisi arka plan rengin
      appBar: AppBar(title: const Text('My AI Library'), centerTitle: true),
      body: BlocBuilder<BookBloc, BookState>(
        builder: (context, state) {
          if (state is BookLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFFD700)),
            );
          } else if (state is BookLibrarySuccess) {
            final savedBooks = state.savedBooks;

            if (savedBooks.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.bookmark_border_rounded,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Your library is empty.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Search and save books with AI features!',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              );
            }

            // SQLite'tan gelen kayıtlı kitapların listelenmesi
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: savedBooks.length,
              itemBuilder: (context, index) {
                final book = savedBooks[index];

                // Sağa/Sola kaydırarak kütüphaneden silme (Dismissible)
                return Dismissible(
                  key: Key(book.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.delete_forever_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  onDismissed: (direction) {
                    // BLoC üzerinden SQLite'tan silme tetikleniyor
                    context.read<BookBloc>().add(RemoveBookCalled(book.id));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${book.title} removed from library.'),
                      ),
                    );
                  },
                  child: Card(
                    color: const Color(
                      0xFF121831,
                    ), // Kartların gece mavisi rengi
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      // MODİFİYE: Kitap kapağına süzülerek uçma efekti (Hero) entegre edildi
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child:
                            book.thumbnailUrl != null &&
                                book.thumbnailUrl!.isNotEmpty
                            ? Hero(
                                tag:
                                    'book-cover-${book.id}', // Ana sayfadaki tag ile birebir eşleşiyor
                                child: Image.network(
                                  book.thumbnailUrl!,
                                  width: 50,
                                  height: 75,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      _buildPlaceholderIcon(),
                                ),
                              )
                            : _buildPlaceholderIcon(),
                      ),
                      title: Text(
                        book.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            book.authors,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Okuma Durumu Rozeti (Badge)
                          _buildStatusBadge(book.readingStatus ?? 'To Read'),
                        ],
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: Colors.grey,
                        size: 16,
                      ),
                      onTap: () {
                        // MODİFİYE: Detay ekranına geçerken yumuşak animasyon rotası kullanılıyor
                        Navigator.push(
                          context,
                          _createAnimatedRoute(BookDetailScreen(book: book)),
                        );
                      },
                    ),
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
          return const Center(
            child: Text(
              'An error occurred while loading the library.',
              style: TextStyle(color: Colors.grey),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlaceholderIcon() {
    return Container(
      width: 50,
      height: 75,
      color: Colors.grey[800],
      child: const Icon(Icons.book_rounded, color: Colors.grey),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color badgeColor;
    switch (status) {
      case 'Reading':
        badgeColor = Colors.amber;
        break;
      case 'Completed':
        badgeColor = Colors.green;
        break;
      default:
        badgeColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: badgeColor, width: 0.8),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: badgeColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // MODİFİYE: Sayfayı sağdan sola estetik bir ivmeyle kaydıran animasyon fonksiyonu
  Route _createAnimatedRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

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
      transitionDuration: const Duration(milliseconds: 350),
    );
  }
}
