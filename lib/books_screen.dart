import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'cart_badge.dart';
import 'models/book.dart';
import 'models/cart.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});
  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    debugPrint('BooksScreen build');
    final visible = books.where(
      (b) =>
          '${b.title} ${b.author}'.toLowerCase().contains(search.toLowerCase()),
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Books'),
        actions: const [CartBadge()],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search books',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => search = value),
            ),
          ),
        ),
      ),
      body: ListView(children: [for (final b in visible) BookRow(book: b)]),
    );
  }
}

class BookRow extends StatelessWidget {
  const BookRow({super.key, required this.book});
  final Book book;

  @override
  Widget build(BuildContext context) {
    final added = context.select<Cart, bool>((c) => c.items.contains(book));
    debugPrint('row ${book.title}');
    return ListTile(
      title: Text(book.title),
      subtitle: Text('${book.author}\n${book.price} ₸'),
      isThreeLine: true,
      trailing: added
          ? const Text('Added')
          : OutlinedButton(
              onPressed: () {
                final ok = context.read<Cart>().add(book);
                if (ok) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text('Added')));
                }
              },
              child: const Text('Add'),
            ),
    );
  }
}
