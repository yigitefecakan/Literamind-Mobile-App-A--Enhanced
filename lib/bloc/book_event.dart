import '../models/book_model.dart';

abstract class BookEvent {}

// Triggered when the user searches for a book keyword
class SearchBooksCalled extends BookEvent {
  final String query;
  SearchBooksCalled(this.query);
}

// Triggered when the user wants to see their personal SQLite library
class LoadLibraryCalled extends BookEvent {}

// Triggered when saving a new book with its Gemini teaser to SQLite
class SaveBookCalled extends BookEvent {
  final BookModel book;
  SaveBookCalled(this.book);
}

// Triggered when updating the reading status of a saved book
class UpdateBookStatusCalled extends BookEvent {
  final BookModel book;
  UpdateBookStatusCalled(this.book);
}

// Triggered when deleting a book from the local database
class RemoveBookCalled extends BookEvent {
  final String id;
  RemoveBookCalled(this.id);
}