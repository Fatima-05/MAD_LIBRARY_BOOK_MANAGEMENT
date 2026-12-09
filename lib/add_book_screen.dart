import 'package:flutter/material.dart';
import 'book.dart';

class AddBookScreen extends StatefulWidget {
  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _isbnController = TextEditingController();
  final _categoryController = TextEditingController();
  final _copiesController = TextEditingController();
  final _yearController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _isbnController.dispose();
    _categoryController.dispose();
    _copiesController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  Future<void> saveBook() async {
    if (!_formKey.currentState!.validate()) return;

    final isbn = _isbnController.text.trim();

    // check if this ISBN is already in the library
    final existing = await booksRef.doc(isbn).get();
    if (existing.exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This book is already in the library')),
      );
      return;
    }

    final book = Book(
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      isbn: isbn,
      category: _categoryController.text.trim(),
      copies: int.parse(_copiesController.text),
      year: int.parse(_yearController.text),
    );

    await booksRef.doc(isbn).set(book);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Book added successfully')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Book')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Title is required' : null,
              ),
              TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(labelText: 'Author'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Author is required' : null,
              ),
              TextFormField(
                controller: _isbnController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'ISBN'),
                validator: (value) {
                  if (value == null || !RegExp(r'^\d{13}$').hasMatch(value.trim())) {
                    return 'ISBN must be exactly 13 digits';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Category'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Category is required' : null,
              ),
              TextFormField(
                controller: _copiesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Copies'),
                validator: (value) {
                  final copies = int.tryParse(value ?? '');
                  if (copies == null || copies < 1) {
                    return 'Copies must be a whole number of 1 or more';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _yearController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Year'),
                validator: (value) {
                  final year = int.tryParse(value ?? '');
                  if (year == null || year < 1900 || year > DateTime.now().year) {
                    return 'Year must be between 1900 and ${DateTime.now().year}';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: saveBook, child: const Text('Save Book')),
            ],
          ),
        ),
      ),
    );
  }
}