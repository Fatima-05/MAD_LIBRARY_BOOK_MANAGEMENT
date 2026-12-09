import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  String title;
  String author;
  String isbn;
  String category;
  int copies;
  int year;
  DateTime? addedOn;
  DateTime? updatedOn;

  Book({
    required this.title,
    required this.author,
    required this.isbn,
    required this.category,
    required this.copies,
    required this.year,
    this.addedOn,
    this.updatedOn,
  });

  factory Book.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data()!;
    return Book(
      title: data['title'],
      author: data['author'],
      isbn: data['isbn'],
      category: data['category'],
      copies: data['copies'],
      year: data['year'],
      addedOn: (data['addedOn'] as Timestamp?)?.toDate(),
      updatedOn: (data['updatedOn'] as Timestamp?)?.toDate(),
    );
  }

  // only used when a book is created, so addedOn is the server time
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'author': author,
      'isbn': isbn,
      'category': category,
      'copies': copies,
      'year': year,
      'addedOn': FieldValue.serverTimestamp(),
    };
  }
}

// collection reference that reads/writes Book objects directly
final booksRef = FirebaseFirestore.instance.collection('books').withConverter<Book>(
      fromFirestore: Book.fromFirestore,
      toFirestore: (book, options) => book.toFirestore(),
    );