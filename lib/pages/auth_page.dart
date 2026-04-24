import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../logic/auth_bloc.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  String role = 'user';
  bool isLogin = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isLogin ? "Вход" : "Регистрация")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: "Email")),
            TextField(controller: passCtrl, decoration: const InputDecoration(labelText: "Пароль"), obscureText: true),
            if (!isLogin)
              DropdownButton<String>(
                value: role,
                items: ['user', 'manager', 'admin'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => role = v!),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (isLogin) {
                  context.read<AuthBloc>().add(SignInRequested(emailCtrl.text, passCtrl.text));
                } else {
                  context.read<AuthBloc>().add(SignUpRequested(emailCtrl.text, passCtrl.text, role));
                }
              },
              child: Text(isLogin ? "Войти" : "Создать аккаунт"),
            ),
            TextButton(
              onPressed: () => setState(() => isLogin = !isLogin),
              child: Text(isLogin ? "Нет аккаунта? Регистрация" : "Уже есть аккаунт? Вход"),
            ),
            if (isLogin)
              TextButton(
                onPressed: () => context.read<AuthBloc>().add(ResetPasswordRequested(emailCtrl.text)),
                child: const Text("Забыли пароль?"),
              ),
            BlocListener<AuthBloc, AuthState>(
              listener: (context, state) {
                if (state is AuthError) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error)));
                }
              },
              child: const SizedBox(),
            )
          ],
        ),
      ),
    );
  }
}