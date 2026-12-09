import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'book.dart';

class DetailsScreen extends StatefulWidget {
  final Book book;
  const DetailsScreen({super.key, required this.book});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late Book book;

  @override
  void initState() {
    super.initState();
    book = widget.book;
  }

  Future<void> openEdit() async {
    final updatedBook =
        await Navigator.pushNamed(context, '/edit', arguments: book);
    if (updatedBook != null) {
      setState(() {
        book = updatedBook as Book;
      });
    }
  }

  Future<void> changeCopies(int amount) async {
    if (amount == -1 && book.copies == 0) return; // never go below 0

    await booksRef
        .doc(book.isbn)
        .update({'copies': FieldValue.increment(amount)});
    setState(() {
      book.copies += amount;
    });
  }

  Future<void> deleteBook() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete book'),
        content: Text('Are you sure you want to delete "${book.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await booksRef.doc(book.isbn).delete();
      Navigator.pop(context); // back to Home, which refreshes the list
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Title: ${book.title}'),
            Text('Author: ${book.author}'),
            Text('ISBN: ${book.isbn}'),
            Text('Category: ${book.category}'),
            Text('Year: ${book.year}'),
            Text('Added on: ${book.addedOn ?? 'N/A'}'),
            const SizedBox(height: 10),
            Row(
              children: [
                Text('Copies: ${book.copies}'),
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () => changeCopies(-1),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => changeCopies(1),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                ElevatedButton(onPressed: openEdit, child: const Text('Edit')),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: deleteBook, child: const Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}