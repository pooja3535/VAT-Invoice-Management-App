import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vat_invoice_application/screens/home_screen.dart';

import 'package:vat_invoice_application/bloc/auth_bloc.dart';
import 'package:vat_invoice_application/bloc/auth_state.dart';
import 'package:vat_invoice_application/screens/login_screen.dart';
import 'package:vat_invoice_application/services/api.dart';
import 'package:vat_invoice_application/supply/supply_bloc.dart';
import 'package:vat_invoice_application/supply/supply_event.dart';
import 'package:vat_invoice_application/utils/colors.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [BlocProvider<AuthBloc>(create: (context) => AuthBloc()),
      BlocProvider(create: (context) => SupplierBloc(ApiService())..add(FetchSuppliers())),

        
      
],
      child: MaterialApp(
        title: 'VAT Invoice Application',
        debugShowCheckedModeBanner: false,
        home: AuthenticatedScreen(),
      ),
    );
  }
}

class AuthenticatedScreen extends StatelessWidget {
  const AuthenticatedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          return const HomeScreen();
        } else if (state is AuthUnauthenticated) {
          return const Loginscreen();
        } else if (state is AuthInitial) {
          return const Loginscreen();
        } else {
           return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color:addColor.primary)));
      }
      }
    );
  }
}
  
  
   