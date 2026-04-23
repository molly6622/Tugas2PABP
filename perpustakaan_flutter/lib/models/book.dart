// lib/models/book.dart
class Book {
  final int id;
  final String title;
  final String author;
  final String? isbn;
  final String? genre;
  final String? publisher;
  final int? year;
  final int stock;
  final String? description;
  final String? coverUrl;

  Book({
    required this.id,
    required this.title,
    required this.author,
    this.isbn,
    this.genre,
    this.publisher,
    this.year,
    required this.stock,
    this.description,
    this.coverUrl,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      title: json['title'],
      author: json['author'],
      isbn: json['isbn'],
      genre: json['genre'],
      publisher: json['publisher'],
      year: json['year'],
      stock: json['stock'] ?? 0,
      description: json['description'],
      coverUrl: json['cover_url'],
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'author': author,
    'isbn': isbn,
    'genre': genre,
    'publisher': publisher,
    'year': year,
    'stock': stock,
    'description': description,
  };
}
