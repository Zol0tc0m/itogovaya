import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

abstract class OrderEvent {}
class LoadOrders extends OrderEvent {}
class UpdateOrders extends OrderEvent { final List<Map<String, dynamic>> orders; UpdateOrders(this.orders); }
class AddOrder extends OrderEvent { final Map<String, dynamic> orderData; AddOrder(this.orderData); }

abstract class OrderState {}
class OrderLoading extends OrderState {}
class OrderLoaded extends OrderState { final List<Map<String, dynamic>> orders; OrderLoaded(this.orders); }

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final _db = FirebaseFirestore.instance;

  OrderBloc() : super(OrderLoading()) {
    on<LoadOrders>((event, emit) {
      _db.collection('orders').orderBy('date', descending: true).snapshots().listen((snapshot) {
        final orders = snapshot.docs.map((doc) => doc.data()).toList();
        add(UpdateOrders(orders));
      });
    });
    on<UpdateOrders>((event, emit) => emit(OrderLoaded(event.orders)));
    on<AddOrder>((event, emit) async => await _db.collection('orders').add(event.orderData));
  }
}