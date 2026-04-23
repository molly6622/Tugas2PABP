// lib/models/user.dart
class User {
  final int id;
  final String name;
  final String email;
  final String role;

  User({required this.id, required this.name, required this.email, required this.role});

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    name: json['name'],
    email: json['email'],
    role: json['role'],
  );

  bool get isAdmin => role == 'admin';
}

class Member {
  final int id;
  final String memberCode;
  final String status;
  final String? address;
  final String? phone;

  Member({required this.id, required this.memberCode, required this.status, this.address, this.phone});

  factory Member.fromJson(Map<String, dynamic> json) => Member(
    id: json['id'],
    memberCode: json['member_code'],
    status: json['status'],
    address: json['address'],
    phone: json['phone'],
  );
}

class AuthData {
  final String token;
  final User user;
  final Member? member;

  AuthData({required this.token, required this.user, this.member});

  factory AuthData.fromJson(Map<String, dynamic> json) => AuthData(
    token: json['token'],
    user: User.fromJson(json['user']),
    member: json['member'] != null ? Member.fromJson(json['member']) : null,
  );
}

// lib/models/loan.dart
class Loan {
  final int id;
  final int memberId;
  final int bookId;
  final String loanDate;
  final String dueDate;
  final String? returnDate;
  final String status;
  // Joined fields
  final String? bookTitle;
  final String? author;
  final String? genre;
  final String? memberName;
  final String? memberCode;

  Loan({
    required this.id,
    required this.memberId,
    required this.bookId,
    required this.loanDate,
    required this.dueDate,
    this.returnDate,
    required this.status,
    this.bookTitle,
    this.author,
    this.genre,
    this.memberName,
    this.memberCode,
  });

  factory Loan.fromJson(Map<String, dynamic> json) => Loan(
    id: json['id'],
    memberId: json['member_id'],
    bookId: json['book_id'],
    loanDate: json['loan_date'],
    dueDate: json['due_date'],
    returnDate: json['return_date'],
    status: json['status'],
    bookTitle: json['title'] ?? json['book_title'],
    author: json['author'],
    genre: json['genre'],
    memberName: json['member_name'],
    memberCode: json['member_code'],
  );

  bool get isOverdue {
    if (returnDate != null) return false;
    final due = DateTime.parse(dueDate);
    return DateTime.now().isAfter(due);
  }

  String get statusLabel {
    if (returnDate != null) return 'Dikembalikan';
    if (isOverdue) return 'Terlambat';
    return 'Dipinjam';
  }
}

class DashboardStats {
  final int totalBooks;
  final int totalMembers;
  final int activeLoans;
  final int overdueLoans;
  final List<Loan> recentLoans;

  DashboardStats({
    required this.totalBooks,
    required this.totalMembers,
    required this.activeLoans,
    required this.overdueLoans,
    required this.recentLoans,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) => DashboardStats(
    totalBooks: json['total_books'],
    totalMembers: json['total_members'],
    activeLoans: json['active_loans'],
    overdueLoans: json['overdue_loans'],
    recentLoans: (json['recent_loans'] as List).map((e) => Loan.fromJson(e)).toList(),
  );
}
