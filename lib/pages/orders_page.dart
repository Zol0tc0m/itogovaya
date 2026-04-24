import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../logic/order_bloc.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("ВСЕ ЗАКАЗЫ")),
      body: BlocBuilder<OrderBloc, OrderState>(
        builder: (context, state) {
          if (state is OrderLoading) return const Center(child: CircularProgressIndicator());
          if (state is OrderLoaded) {
            if (state.orders.isEmpty) return const Center(child: Text("Заказов пока нет"));
            return ListView.builder(
              itemCount: state.orders.length,
              itemBuilder: (context, index) {
                final order = state.orders[index];
                final List items = order['items'] ?? [];
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("ЗАКАЗЧИК: ${order['customer']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text("ТЕЛЕФОН: ${order['phone']}"),
                        Text("АДРЕС: ${order['address']}"),
                        const Divider(),
                        Text("ТОВАРЫ: ${items.map((i) => i['name']).join(', ')}"),
                        Text("ИТОГО: ${order['total']} ₽", style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                );
              },
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}