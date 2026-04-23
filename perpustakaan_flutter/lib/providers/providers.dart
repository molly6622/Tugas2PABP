import 'package:flutter/foundation.dart';
import '../models/book.dart';
import '../models/models.dart';
import '../services/api_service.dart';

enum DataState { idle, loading, success, error }

// ==================== BOOK PROVIDER ====================
class BookProvider extends ChangeNotifier {
  DataState _state = DataState.idle;
  List<Book> _books = [];
  Book? _selectedBook;
  List<String> _genres = ['Semua'];
  String? _error;
  String _searchQuery = '';
  String _selectedGenre = 'Semua';
  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;

  DataState get state => _state;
  List<Book> get books => _books;
  Book? get selectedBook => _selectedBook;
  List<String> get genres => _genres;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get selectedGenre => _selectedGenre;
  bool get isLoading => _state == DataState.loading;
  bool get hasMore => _hasMore;

  Future<void> fetchBooks({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _books = [];
      _hasMore = true;
    }

    if (!_hasMore && !refresh) return;

    _state = DataState.loading;
    _error = null;
    notifyListeners();

    try {
      final result = await ApiService.getBooks(
        search: _searchQuery,
        genre: _selectedGenre,
        page: _currentPage,
      );
      final List<Book> newBooks = (result['data'] as List).map((e) => Book.fromJson(e)).toList();
      final pagination = result['pagination'];

      if (refresh || _currentPage == 1) {
        _books = newBooks;
      } else {
        _books.addAll(newBooks);
      }

      _totalPages = pagination['total_pages'];
      _hasMore = _currentPage < _totalPages;
      _currentPage++;
      _state = DataState.success;
    } catch (e) {
      _error = e.toString();
      _state = DataState.error;
    }
    notifyListeners();
  }

  Future<void> fetchBookDetail(int id) async {
    _state = DataState.loading;
    notifyListeners();
    try {
      final result = await ApiService.getBookById(id);
      _selectedBook = Book.fromJson(result['data']);
      _state = DataState.success;
    } catch (e) {
      _error = e.toString();
      _state = DataState.error;
    }
    notifyListeners();
  }

  Future<void> fetchGenres() async {
    try {
      final result = await ApiService.getGenres();
      _genres = ['Semua', ...(result['data'] as List).cast<String>()];
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> createBook(Map<String, dynamic> data) async {
    try {
      await ApiService.createBook(data);
      await fetchBooks(refresh: true);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateBook(int id, Map<String, dynamic> data) async {
    try {
      await ApiService.updateBook(id, data);
      await fetchBooks(refresh: true);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteBook(int id) async {
    try {
      await ApiService.deleteBook(id);
      _books.removeWhere((b) => b.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  void setSearch(String query) {
    _searchQuery = query;
    fetchBooks(refresh: true);
  }

  void setGenre(String genre) {
    _selectedGenre = genre;
    fetchBooks(refresh: true);
  }
}

// ==================== LOAN PROVIDER ====================
class LoanProvider extends ChangeNotifier {
  DataState _state = DataState.idle;
  List<Loan> _loans = [];
  DashboardStats? _stats;
  String? _error;

  DataState get state => _state;
  List<Loan> get loans => _loans;
  DashboardStats? get stats => _stats;
  String? get error => _error;
  bool get isLoading => _state == DataState.loading;

  Future<void> fetchMyLoans() async {
    _state = DataState.loading;
    _error = null;
    notifyListeners();
    try {
      final result = await ApiService.getMyLoans();
      _loans = (result['data'] as List).map((e) => Loan.fromJson(e)).toList();
      _state = DataState.success;
    } catch (e) {
      _error = e.toString();
      _state = DataState.error;
    }
    notifyListeners();
  }

  Future<void> fetchAllLoans({String? status}) async {
    _state = DataState.loading;
    _error = null;
    notifyListeners();
    try {
      final result = await ApiService.getLoans(status: status);
      _loans = (result['data'] as List).map((e) => Loan.fromJson(e)).toList();
      _state = DataState.success;
    } catch (e) {
      _error = e.toString();
      _state = DataState.error;
    }
    notifyListeners();
  }

  Future<void> fetchDashboard() async {
    _state = DataState.loading;
    notifyListeners();
    try {
      final result = await ApiService.getDashboard();
      _stats = DashboardStats.fromJson(result['data']);
      _state = DataState.success;
    } catch (e) {
      _error = e.toString();
      _state = DataState.error;
    }
    notifyListeners();
  }

  Future<bool> createLoan(int memberId, int bookId, String dueDate) async {
    try {
      await ApiService.createLoan(memberId, bookId, dueDate);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> returnBook(int loanId) async {
    try {
      await ApiService.returnBook(loanId);
      final idx = _loans.indexWhere((l) => l.id == loanId);
      if (idx != -1) {
        await fetchAllLoans();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
  Future<bool> cancelLoan(int loanId) async {
  try {
    await ApiService.cancelLoan(loanId);
    await fetchMyLoans();
    return true;
  } catch (e) {
    _error = e.toString();
    notifyListeners();
    return false;
  }
}
}

// ==================== MEMBER PROVIDER ====================
class MemberProvider extends ChangeNotifier {
  DataState _state = DataState.idle;
  List<Member> _members = [];
  String? _error;

  DataState get state => _state;
  List<Member> get members => _members;
  String? get error => _error;
  bool get isLoading => _state == DataState.loading;

  Future<void> fetchMembers({String? search}) async {
    _state = DataState.loading;
    _error = null;
    notifyListeners();
    try {
      final result = await ApiService.getMembers(search: search);
      _members = (result['data'] as List).map((e) {
        return Member(
          id: e['id'],
          memberCode: e['member_code'],
          status: e['status'],
          address: e['address'],
          phone: e['phone'],
        );
      }).toList();
      _state = DataState.success;
    } catch (e) {
      _error = e.toString();
      _state = DataState.error;
    }
    notifyListeners();
  }
}
