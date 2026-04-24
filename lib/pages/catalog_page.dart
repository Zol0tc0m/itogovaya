import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../logic/catalog_bloc.dart';
import '../logic/cart_cubit.dart';
import '../logic/auth_bloc.dart';
import 'product_detail_page.dart';
import 'cart_page.dart';
import 'orders_page.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        String role = 'user';
        if (authState is Authenticated) role = authState.role;

        return Scaffold(
          appBar: AppBar(
            leading: role == 'admin'
                ? IconButton(icon: const Icon(Icons.history), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrdersPage())))
                : IconButton(icon: const Icon(Icons.logout), onPressed: () => context.read<AuthBloc>().add(SignOutRequested())),
            title: const Text('ЭлектроМир', style: TextStyle(fontWeight: FontWeight.bold)),
            centerTitle: true,
            actions: [
              PopupMenuButton<SortOption>(
                icon: const Icon(Icons.sort),
                onSelected: (o) => context.read<CatalogBloc>().add(SortCatalog(o)),
                itemBuilder: (context) => [
                  const PopupMenuItem(value: SortOption.original, child: Text("По умолчанию")),
                  const PopupMenuItem(value: SortOption.name, child: Text("А-Я")),
                  const PopupMenuItem(value: SortOption.priceLow, child: Text("Дешевле")),
                  const PopupMenuItem(value: SortOption.priceHigh, child: Text("Дороже")),
                ],
              ),
              BlocBuilder<CartCubit, List<Map<String, dynamic>>>(
                builder: (context, cartItems) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      IconButton(icon: const Icon(Icons.shopping_cart_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage()))),
                      if (cartItems.isNotEmpty)
                        Positioned(right: 8, top: 8, child: CircleAvatar(radius: 8, backgroundColor: Colors.red, child: Text('${cartItems.length}', style: const TextStyle(color: Colors.white, fontSize: 10)))),
                    ],
                  );
                },
              ),
              if (role == 'admin') IconButton(icon: const Icon(Icons.logout), onPressed: () => context.read<AuthBloc>().add(SignOutRequested())),
            ],
          ),
          body: BlocBuilder<CatalogBloc, CatalogState>(
            builder: (context, state) {
              if (state is CatalogLoading) return const Center(child: CircularProgressIndicator());
              if (state is CatalogLoaded) {
                if (state.products.isEmpty) return const Center(child: Text("Товаров пока нет"));
                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.8, crossAxisSpacing: 10, mainAxisSpacing: 10),
                  itemCount: state.products.length,
                  itemBuilder: (context, index) {
                    final item = state.products[index];
                    return Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: Stack(
                        children: [
                          InkWell(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailPage(product: item))),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.devices, size: 50, color: Colors.indigo), // Заглушка вместо фото
                                  const SizedBox(height: 10),
                                  Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center, maxLines: 1),
                                  Text("${item['price']} ₽"),
                                  const SizedBox(height: 5),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 30)),
                                    onPressed: () => context.read<CartCubit>().addToCart(item),
                                    child: const Text("В КОРЗИНУ", style: TextStyle(fontSize: 10)),
                                  )
                                ],
                              ),
                            ),
                          ),
                          if (role == 'manager' || role == 'admin')
                            Positioned(right: 0, child: IconButton(icon: const Icon(Icons.close, color: Colors.red, size: 20), onPressed: () => _confirmDelete(context, item))),
                        ],
                      ),
                    );
                  },
                );
              }
              return const SizedBox();
            },
          ),
          floatingActionButton: (role == 'manager' || role == 'admin')
              ? FloatingActionButton(backgroundColor: Colors.indigo, foregroundColor: Colors.white, onPressed: () => _showAddProductDialog(context), child: const Icon(Icons.add))
              : null,
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Удалить товар?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Отмена")),
          TextButton(onPressed: () {
            context.read<CatalogBloc>().add(DeleteProduct(item['id']));
            Navigator.pop(context);
          }, child: const Text("Удалить", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }

  void _showAddProductDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Добавить товар"),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Название"), validator: (v) => v!.isEmpty ? "Обязательно" : null),
              TextFormField(controller: priceCtrl, decoration: const InputDecoration(labelText: "Цена"), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? "Обязательно" : null),
              TextFormField(controller: descCtrl, decoration: const InputDecoration(labelText: "Описание"), validator: (v) => v!.isEmpty ? "Обязательно" : null),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Отмена")),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                context.read<CatalogBloc>().add(AddProduct({
                  'name': nameCtrl.text,
                  'price': double.parse(priceCtrl.text),
                  'description': descCtrl.text,
                  'createdAt': DateTime.now().toIso8601String(),
                }));
                Navigator.pop(context);
              }
            },
            child: const Text("Сохранить"),
          ),
        ],
      ),
    );
  }
}