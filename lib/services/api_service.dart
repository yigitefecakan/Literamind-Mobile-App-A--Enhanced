import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/book_model.dart';

class ApiService {
  // Senin orijinal, dokunulmamış Gemini Anahtarın (Sorunsuz çalışıyor)
  static const String _geminiApiKey = 'BURAYA_API_KEY_GELECEK';

  // 1. Fetch book details from Open Library API (Kotasız, Sınırsız Yeni Sistem!)
  static Future<List<BookModel>> searchBooks(String query) async {
    // Google Books'u kovduk! Artık tamamen ücretsiz ve kotasız OpenLibrary kullanıyoruz.
    // Boşlukları + ile değiştiriyoruz ki URL bozulmasın (örn: lord of the rings -> lord+of+the+rings)
    final formattedQuery = query.replaceAll(' ', '+');
    final url = Uri.parse(
      'https://openlibrary.org/search.json?q=$formattedQuery&limit=10',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List docs = data['docs'] ?? [];

        return docs.map((doc) {
          final List<dynamic>? authorsList = doc['author_name'];
          final coverId = doc['cover_i'];

          // OpenLibrary bazen ilk cümleyi (first_sentence) verir, vermezse varsayılan bir metin atıyoruz.
          // Zaten bizim asıl işimiz Gemini'nin aşağıda yazacağı o efsane teaser!
          List<dynamic>? firstSentenceList = doc['first_sentence'];
          String descriptionText = 'A fascinating book waiting to be explored.';
          if (firstSentenceList != null && firstSentenceList.isNotEmpty) {
            descriptionText = firstSentenceList[0].toString();
          }

          return BookModel(
            id:
                doc['key']?.toString() ??
                DateTime.now().millisecondsSinceEpoch.toString(),
            title: doc['title'] ?? 'Unknown Book',
            authors: authorsList != null
                ? authorsList.join(', ')
                : 'Unknown Author',
            thumbnailUrl: coverId != null
                ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
                : null,
            description: descriptionText,
            readingStatus: 'To Read',
          );
        }).toList();
      } else {
        print('=== OPEN LIBRARY HATA ===');
        print('Status Code: ${response.statusCode}');
        throw Exception('Failed to load books from Open Library');
      }
    } catch (e, stacktrace) {
      print('=== KESİN HATA BURADA YİĞİT EFE ===');
      print('Hata Mesajı: $e');
      print('=====================================');
      throw Exception('Failed to fetch books: $e');
    }
  }

  // 2. Generate a spoiler-free literary atmosphere text using Gemini AI
  static Future<String> generateSpoilerFreeTeaser(
    String title,
    String summary,
  ) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _geminiApiKey,
      );

      final prompt =
          '''
        You are a highly literary book assistant. Write a short, mystical, and deeply engaging atmosphere teaser for the book titled "$title". 
        Context info (if any): "$summary"
        
        Rules:
        1. Keep it under 4-5 sentences.
        2. Focus on the mood, philosophy, and the core feeling of the book.
        3. Write entirely in English.
        4. Make it sound like a premium back-cover blurb.
        5. Absolutely DO NOT include any spoilers, ending details, or specific plot twists.
      ''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      return response.text ?? 'AI Teaser could not be generated.';
    } catch (e) {
      print('=== GEMINI AI HATASI ===');
      print('Hata: $e');
      print('========================');
      return 'The AI assistant is currently busy, but this masterpiece still awaits your discovery...';
    }
  }
}
