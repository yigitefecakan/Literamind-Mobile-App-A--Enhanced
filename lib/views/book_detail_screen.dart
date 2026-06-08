import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/book_model.dart';
import '../services/api_service.dart';
import '../bloc/book_bloc.dart';
import '../bloc/book_event.dart';

class BookDetailScreen extends StatefulWidget {
  final BookModel book;
  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  late Future<String> _aiTeaserFuture;
  String _currentStatus = 'To Read';

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.book.readingStatus ?? 'To Read';

    // AKILLI VERİ AKIŞI: Kitap zaten yerel SQL'de varsa ve teaser'ı üretildiyse
    // Gemini'ye tekrar istek atıp kotayı tüketmiyoruz, direkt yerel veriyi basıyoruz.
    if (widget.book.aiTeaser != null && widget.book.aiTeaser!.isNotEmpty) {
      _aiTeaserFuture = Future.value(widget.book.aiTeaser);
    } else {
      // Kitap ilk defa aranmışsa canlı olarak Gemini'den çekiyoruz
      _aiTeaserFuture = ApiService.generateSpoilerFreeTeaser(
        widget.book.title,
        widget.book.description ?? 'No description available for this book.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      appBar: AppBar(
        title: Text(widget.book.title),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Kitap Kapağı
            if (widget.book.thumbnailUrl != null)
              Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 15,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  // MODİFİYE: Ana sayfa ve kütüphaneden gelen kapağı uçuş efektiyle karşılayan Hero widget'ı
                  child: Hero(
                    tag:
                        'book-cover-${widget.book.id}', // Diğer ekranlardaki tag ile birebir eşleşiyor
                    child: Image.network(
                      widget.book.thumbnailUrl!,
                      height: 250,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.book,
                        size: 100,
                        color: Colors.white24,
                      ),
                    ),
                  ),
                ),
              )
            else
              const Icon(Icons.book, size: 120, color: Colors.white24),

            const SizedBox(height: 24),

            // Kitap Adı ve Yazar
            Text(
              widget.book.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              widget.book.authors,
              style: const TextStyle(
                fontSize: 16,
                fontStyle: FontStyle.italic,
                color: Colors.white60,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 24),

            // === OKUMA DURUMU SEÇİMİ VE KAYDETME BUTONLARI ===
            Card(
              color: const Color(0xFF121831),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Durum Seçim Dropdown Menüsü
                    DropdownButton<String>(
                      value: _currentStatus,
                      dropdownColor: const Color(0xFF121831),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      items: <String>['To Read', 'Reading', 'Completed'].map((
                        String value,
                      ) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        if (newValue != null) {
                          setState(() {
                            _currentStatus = newValue;
                          });
                          // Eğer kitap zaten kütüphanedeyse anında SQL durumunu da güncelliyoruz
                          if (widget.book.aiTeaser != null) {
                            final updatedBook = BookModel(
                              id: widget.book.id,
                              title: widget.book.title,
                              authors: widget.book.authors,
                              thumbnailUrl: widget.book.thumbnailUrl,
                              description: widget.book.description,
                              aiTeaser: widget.book.aiTeaser,
                              readingStatus: newValue,
                            );
                            context.read<BookBloc>().add(
                              UpdateBookStatusCalled(updatedBook),
                            );
                          }
                        }
                      },
                    ),

                    // Kütüphaneye Ekleme / Kaydetme Butonu
                    ElevatedButton.icon(
                      onPressed: () {
                        // Seçilen okuma durumunu modele yedirip BLoC'a ateşliyoruz
                        final bookToSave = BookModel(
                          id: widget.book.id,
                          title: widget.book.title,
                          authors: widget.book.authors,
                          thumbnailUrl: widget.book.thumbnailUrl,
                          description: widget.book.description,
                          readingStatus: _currentStatus,
                        );

                        context.read<BookBloc>().add(
                          SaveBookCalled(bookToSave),
                        );

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.green,
                            content: Text(
                              '"${widget.book.title}" saved to your AI Library as $_currentStatus!',
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD700),
                        foregroundColor: const Color(0xFF0A0E1A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.bookmark_add_rounded),
                      label: const Text(
                        'Save to Library',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            const Divider(color: Colors.white12, thickness: 1),
            const SizedBox(height: 16),

            // Gemini AI Teaser Başlığı
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.auto_awesome, color: Color(0xFFFFD700), size: 22),
                SizedBox(width: 8),
                Text(
                  'LiteraMind AI Teaser',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFD700),
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // FutureBuilder Bölümü
            FutureBuilder<String>(
              future: _aiTeaserFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        CircularProgressIndicator(
                          color: Color(0xFFFFD700),
                          strokeWidth: 3,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Gemini is composing the teaser...',
                          style: TextStyle(color: Colors.white54, fontSize: 14),
                        ),
                      ],
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'AI is currently resting. Try again later.',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                  );
                } else {
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withOpacity(0.05),
                          Colors.white.withOpacity(0.02),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Text(
                      snapshot.data ?? '',
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        color: Colors.white70,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
