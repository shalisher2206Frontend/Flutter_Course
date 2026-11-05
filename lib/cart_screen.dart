import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/cart.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool expanded = true;

  Future<void> clearCart() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear cart?'),
        content: const Text('Remove all books?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed == true) context.read<Cart>().clear();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Cart'),
      actions: [
        TextButton(onPressed: clearCart, child: const Text('Clear cart')),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          child: Consumer<Cart>(
            builder: (context, cart, _) => cart.count == 0
                ? const Center(child: Text('Cart is empty'))
                : ListView(
                    children: [
                      for (final b in cart.items)
                        ListTile(
                          title: Text(b.title),
                          subtitle: Text('${b.price} ₸ ×${cart.qtyOf(b)}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Increase quantity',
                                icon: const Icon(Icons.add),
                                onPressed: () => cart.increment(b),
                              ),
                              IconButton(
                                tooltip: 'Remove book',
                                icon: const Icon(Icons.close),
                                onPressed: () => cart.remove(b),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ),
        Consumer<Cart>(
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt_long),
              SizedBox(width: 8),
              Text('Total'),
            ],
          ),
          builder: (context, cart, child) => ListTile(
            leading: child!,
            title: expanded ? Text('${cart.total} ₸') : null,
            trailing: IconButton(
              tooltip: 'Toggle total',
              icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
              onPressed: () => setState(() => expanded = !expanded),
            ),
          ),
        ),
      ],
    ),
  );
}
