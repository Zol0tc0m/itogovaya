import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../logic/cart_cubit.dart';

class ProductDetailPage extends StatelessWidget {
  final Map<String, dynamic> product;
  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product['name'])),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Icon(Icons.devices, size: 100, color: Colors.indigo), // Иконка вместо фото
            const SizedBox(height: 20),
            Text(product['name'], style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            Text("${product['price']} ₽", style: const TextStyle(fontSize: 22, color: Colors.indigo)),
            const Divider(height: 40),
            Align(alignment: Alignment.centerLeft, child: Text(product['description'] ?? "Описание отсутствует", style: const TextStyle(fontSize: 16, height: 1.5))),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                onPressed: () {
                  context.read<CartCubit>().addToCart(product);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Добавлено в корзину")));
                },
                child: const Text("ДОБАВИТЬ В КОРЗИНУ"),
              ),
            )
          ],
        ),
      ),
    );
  }
}