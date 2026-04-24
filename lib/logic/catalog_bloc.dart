import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum SortOption { original, name, priceLow, priceHigh }

abstract class CatalogEvent {}
class LoadCatalog extends CatalogEvent {}
class UpdateCatalog extends CatalogEvent { 
  final List<Map<String, dynamic>> products; 
  UpdateCatalog(this.products); 
}
class AddProduct extends CatalogEvent { 
  final Map<String, dynamic> product; 
  AddProduct(this.product); 
}
class DeleteProduct extends CatalogEvent { 
  final String id; 
  DeleteProduct(this.id); 
}
class SortCatalog extends CatalogEvent { 
  final SortOption option; 
  SortCatalog(this.option); 
}

abstract class CatalogState {}
class CatalogLoading extends CatalogState {}
class CatalogLoaded extends CatalogState {
  final List<Map<String, dynamic>> products;
  final SortOption currentSort;
  CatalogLoaded(this.products, {this.currentSort = SortOption.original});
}

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  final _db = FirebaseFirestore.instance;
  List<Map<String, dynamic>> _allProducts = [];

  CatalogBloc() : super(CatalogLoading()) {
    // Подписка на поток данных из Firebase
    on<LoadCatalog>((event, emit) {
      _db.collection('products').snapshots().listen((snapshot) {
        _allProducts = snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        }).toList();
        // Когда данные в Firebase изменились, посылаем событие обновления
        add(UpdateCatalog(_allProducts));
      });
    });

    on<UpdateCatalog>((event, emit) => emit(CatalogLoaded(event.products)));

    on<AddProduct>((event, emit) async {
      await _db.collection('products').add(event.product);
      // LoadCatalog вызывать не нужно, так как .listen сам поймает изменения
    });

    on<DeleteProduct>((event, emit) async {
      await _db.collection('products').doc(event.id).delete();
    });

    on<SortCatalog>((event, emit) {
      if (state is CatalogLoaded) {
        final sorted = List<Map<String, dynamic>>.from(_allProducts);
        if (event.option == SortOption.name) sorted.sort((a, b) => a['name'].compareTo(b['name']));
        if (event.option == SortOption.priceLow) sorted.sort((a, b) => a['price'].compareTo(b['price']));
        if (event.option == SortOption.priceHigh) sorted.sort((a, b) => b['price'].compareTo(a['price']));
        emit(CatalogLoaded(event.option == SortOption.original ? _allProducts : sorted, currentSort: event.option));
      }
    });
  }
}