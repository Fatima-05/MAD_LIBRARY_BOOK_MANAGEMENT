import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'book.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String category = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget buildList(String tab) {
    Query<Book> query = booksRef;

    if (tab == 'available') {
      query = query.where('copies', isGreaterThan: 0);
    } else if (tab == 'out') {
      query = query.where('copies', isEqualTo: 0);
    }

    if (category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }

    return FutureBuilder<QuerySnapshot<Book>>(
      future: query.get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) {
          return const Center(child: Text('No books yet'));
        }
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final book = docs[index].data();
            return Card(
              child: ListTile(
                title: Text(book.title),
                subtitle: Text(book.author),
                trailing: Text('Copies: ${book.copies}'),
                onTap: () async {
                  await Navigator.pushNamed(context, '/details',
                      arguments: book);
                  setState(() {}); // refresh list when we come back
                },
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Library Books'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'All'),
              Tab(text: 'Available'),
              Tab(text: 'Out of stock'),
            ],
          ),
        ),
        drawer: Drawer(
          child: ListView(
            children: [
              const DrawerHeader(child: Text('Library Menu')),
              ListTile(
                title: const Text('Home'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                title: const Text('Add Book'),
                onTap: () async {
                  Navigator.pop(context);
                  await Navigator.pushNamed(context, '/add');
                  setState(() {});
                },
              ),
              ListTile(
                title: const Text('About'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/about');
                },
              ),
              ListTile(
                title: const Text('Logout'),
                onTap: () => Navigator.pushNamedAndRemoveUntil(
                    context, '/login', (route) => false),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  labelText: 'Search by category',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) {
                  setState(() {
                    category = value.trim();
                  });
                },
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  buildList('all'),
                  buildList('available'),
                  buildList('out'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}