import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class AuthEvent {}
class AuthCheckRequested extends AuthEvent {}
class SignInRequested extends AuthEvent { final String email, password; SignInRequested(this.email, this.password); }
class SignUpRequested extends AuthEvent { final String email, password, role; SignUpRequested(this.email, this.password, this.role); }
class SignOutRequested extends AuthEvent {}
class ResetPasswordRequested extends AuthEvent { final String email; ResetPasswordRequested(this.email); }

abstract class AuthState {}
class AuthInitial extends AuthState {}
class Authenticated extends AuthState { final User user; final String role; Authenticated(this.user, this.role); }
class Unauthenticated extends AuthState {}
class AuthError extends AuthState { final String error; AuthError(this.error); }

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  AuthBloc() : super(AuthInitial()) {
    on<AuthCheckRequested>((event, emit) async {
      final user = _auth.currentUser;
      if (user != null) {
        final doc = await _db.collection('users').doc(user.uid).get();
        emit(Authenticated(user, doc.data()?['role'] ?? 'user'));
      } else {
        emit(Unauthenticated());
      }
    });

    on<SignUpRequested>((event, emit) async {
      try {
        UserCredential res = await _auth.createUserWithEmailAndPassword(email: event.email, password: event.password);
        await res.user!.sendEmailVerification(); // Подтверждение почты
        await _db.collection('users').doc(res.user!.uid).set({
          'email': event.email,
          'role': event.role,
        });
        emit(AuthError("Письмо подтверждения отправлено на почту!"));
      } catch (e) { emit(AuthError(e.toString())); }
    });

    on<SignInRequested>((event, emit) async {
      try {
        UserCredential res = await _auth.signInWithEmailAndPassword(email: event.email, password: event.password);
        if (!res.user!.emailVerified) {
          emit(AuthError("Сначала подтвердите почту!"));
          return;
        }
        final doc = await _db.collection('users').doc(res.user!.uid).get();
        emit(Authenticated(res.user!, doc.data()?['role'] ?? 'user'));
      } catch (e) { emit(AuthError(e.toString())); }
    });

    on<ResetPasswordRequested>((event, emit) async {
      await _auth.sendPasswordResetEmail(email: event.email);
      emit(AuthError("Ссылка на сброс пароля отправлена!"));
    });

    on<SignOutRequested>((event, emit) async {
      await _auth.signOut();
      emit(Unauthenticated());
    });
  }
}