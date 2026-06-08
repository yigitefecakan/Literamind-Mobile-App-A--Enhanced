import 'package:flutter_bloc/flutter_bloc.dart';
import '../services/book_repository.dart';
import '../models/book_model.dart'; // Yeni model oluşturabilmek için import ekledik
import 'book_event.dart';
import 'book_state.dart';

class BookBloc extends Bloc<BookEvent, BookState> {
  final BookRepository repository;

  BookBloc(this.repository) : super(BookInitial()) {
    // 1. Handling Remote Book Search via Open Library API
    on<SearchBooksCalled>((event, emit) async {
      emit(BookLoading());
      try {
        final books = await repository.searchRemoteBooks(event.query);
        emit(BookSearchSuccess(books));
      } catch (e) {
        emit(BookFailure('Failed to fetch books. Please try again.'));
      }
    });

    // 2. Handling Local Library Fetch from SQLite
    on<LoadLibraryCalled>((event, emit) async {
      emit(BookLoading());
      try {
        final savedBooks = await repository.getLocalLibrary();
        emit(BookLibrarySuccess(savedBooks));
      } catch (e) {
        emit(BookFailure('Failed to load your personal library.'));
      }
    });

    // 3. Generating Gemini Teaser and Saving to Local Database (Hatasız & Güncel Sürüm)
    on<SaveBookCalled>((event, emit) async {
      emit(BookLoading());
      try {
        // İlk olarak Gemini AI'dan spoiler içermeyen o harika tanıtım metnini alıyoruz
        final aiTeaserText = await repository.getAiTeaser(
          event.book.title,
          event.book.description ?? '',
        );

        // Mantık Hatası Çözümü: Gelen yapay zeka verisini modele yedirip yeni bir nesne üretiyoruz
        final bookToSave = BookModel(
          id: event.book.id,
          title: event.book.title,
          authors: event.book.authors,
          thumbnailUrl: event.book.thumbnailUrl,
          description: event.book.description,
          aiTeaser: aiTeaserText, // Gemini metni artık güvende!
          readingStatus:
              event.book.readingStatus ?? 'To Read', // Varsayılan okuma durumu
        );

        // Yapay zeka özellikleriyle donatılmış yeni modelimizi SQLite'a yazıyoruz
        await repository.saveBookToLibrary(bookToSave);

        // Kullanıcı arayüzünün otomatik yenilenmesi için güncel yerel kütüphaneyi çekiyoruz
        final savedBooks = await repository.getLocalLibrary();
        emit(BookLibrarySuccess(savedBooks));
      } catch (e) {
        emit(BookFailure('Failed to save the book with AI features.'));
      }
    });

    // 4. Updating Local Book Status ('To Read', 'Reading', 'Completed')
    on<UpdateBookStatusCalled>((event, emit) async {
      try {
        await repository.updateBookStatus(event.book);
        final savedBooks = await repository.getLocalLibrary();
        emit(BookLibrarySuccess(savedBooks));
      } catch (e) {
        emit(BookFailure('Failed to update book status.'));
      }
    });

    // 5. Removing Book from SQLite
    on<RemoveBookCalled>((event, emit) async {
      try {
        await repository.removeBookFromLibrary(event.id);
        final savedBooks = await repository.getLocalLibrary();
        emit(BookLibrarySuccess(savedBooks));
      } catch (e) {
        emit(BookFailure('Failed to remove the book.'));
      }
    });
  }
}
