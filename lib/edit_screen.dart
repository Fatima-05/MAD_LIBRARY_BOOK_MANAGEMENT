import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'book.dart';

class EditScreen extends StatefulWidget {
  final Book book;
  const EditScreen({super.key, required this.book});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _isbnController;
  late TextEditingController _categoryController;
  late TextEditingController _copiesController;
  late TextEditingController _yearController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.book.title);
    _authorController = TextEditingController(text: widget.book.author);
    _isbnController = TextEditingController(text: widget.book.isbn);
    _categoryController = TextEditingController(text: widget.book.category);
    _copiesController = TextEditingController(text: widget.book.copies.toString());
    _yearController = TextEditingController(text: widget.book.year.toString());
  }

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

  Future<void> saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final newTitle = _titleController.text.trim();
    final newAuthor = _authorController.text.trim();
    final newCategory = _categoryController.text.trim();
    final newCopies = int.parse(_copiesController.text);
    final newYear = int.parse(_yearController.text);

    // only add the fields that actually changed
    final changes = <String, dynamic>{};
    if (newTitle != widget.book.title) changes['title'] = newTitle;
    if (newAuthor != widget.book.author) changes['author'] = newAuthor;
    if (newCategory != widget.book.category) changes['category'] = newCategory;
    if (newCopies != widget.book.copies) changes['copies'] = newCopies;
    if (newYear != widget.book.year) changes['year'] = newYear;
    changes['updatedOn'] = FieldValue.serverTimestamp();

    await booksRef.doc(widget.book.isbn).update(changes);

    final updatedBook = Book(
      title: newTitle,
      author: newAuthor,
      isbn: widget.book.isbn,
      category: newCategory,
      copies: newCopies,
      year: newYear,
      addedOn: widget.book.addedOn,
      updatedOn: DateTime.now(),
    );

    Navigator.pop(context, updatedBook);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Book')),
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
                readOnly: true,
                decoration: const InputDecoration(labelText: 'ISBN (cannot be changed)'),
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
                  if (copies == null || copies < 0) {
                    return 'Copies must be 0 or more';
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
              ElevatedButton(onPressed: saveChanges, child: const Text('Save Changes')),
            ],
          ),
        ),
      ),
    );
  }
}