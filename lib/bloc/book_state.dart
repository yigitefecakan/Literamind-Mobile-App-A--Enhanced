import '../models/book_model.dart';

abstract class BookState {}

// Initial state before any action is taken
class BookInitial extends BookState {}

// Triggered when any asynchronous operation is loading (e.g., API search or database fetch)
class BookLoading extends BookState {}

// Triggered when a book search from Google Books API is successful
class BookSearchSuccess extends BookState {
  final List<BookModel> books;
  BookSearchSuccess(this.books);
}

// Triggered when the local SQLite library is successfully loaded
class BookLibrarySuccess extends BookState {
  final List<BookModel> savedBooks;
  BookLibrarySuccess(this.savedBooks);
}

// Triggered when an operation fails
class BookFailure extends BookState {
  final String errorMessage;
  BookFailure(this.errorMessage);
}