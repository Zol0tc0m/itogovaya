import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart'; // Добавить
import 'firebase_options.dart';
import 'logic/auth_bloc.dart'; // Добавить
import 'pages/auth_page.dart'; // Добавить (файл ниже)
import 'logic/catalog_bloc.dart';
import 'logic/order_bloc.dart';
import 'logic/cart_cubit.dart';
import 'pages/catalog_page.dart';
import 'services/notifiation_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
    );
  await NotificationService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthBloc()..add(AuthCheckRequested())),
        BlocProvider(create: (context) => CatalogBloc()..add(LoadCatalog())),
        BlocProvider(create: (context) => CartCubit()),
        BlocProvider(create: (context) => OrderBloc()..add(LoadOrders())),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: true),
        // Проверка авторизации на входе
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is Authenticated) return const CatalogPage();
            return const AuthPage();
          },
        ),
      ),
    );
  }
}