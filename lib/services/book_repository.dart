import '../models/book_model.dart';
import 'database_helper.dart';
import 'api_service.dart';

class BookRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Remote data: Search from API
  Future<List<BookModel>> searchRemoteBooks(String query) async {
    return await ApiService.searchBooks(query);
  }

  // Remote data: Fetch teaser from Gemini and update model
  Future<String> getAiTeaser(String title, String description) async {
    return await ApiService.generateSpoilerFreeTeaser(title, description);
  }

  // Local data: Fetch user's saved personal library from SQLite
  Future<List<BookModel>> getLocalLibrary() async {
    return await _dbHelper.getAllBooks();
  }

  // Local data: Save a book to personal library
  Future<void> saveBookToLibrary(BookModel book) async {
    await _dbHelper.insertBook(book);
  }

  // Local data: Update reading status ('To Read', 'Reading', 'Completed')
  Future<void> updateBookStatus(BookModel book) async {
    await _dbHelper.updateBook(book);
  }

  // Local data: Delete from library
  Future<void> removeBookFromLibrary(String id) async {
    await _dbHelper.deleteBook(id);
  }
}