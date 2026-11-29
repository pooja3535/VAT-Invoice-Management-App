import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vat_invoice_application/bloc/invoice_bloc.dart';
import 'package:vat_invoice_application/repository/invoice_repo.dart';
import 'package:vat_invoice_application/screens/home_screen.dart';

import 'package:vat_invoice_application/bloc/auth_bloc.dart';
import 'package:vat_invoice_application/bloc/auth_state.dart';
import 'package:vat_invoice_application/screens/invoice_listScreen.dart';
import 'package:vat_invoice_application/screens/invoice_supply_screen.dart';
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
      
       BlocProvider<InvoiceBloc>(
          create: (_) => InvoiceBloc(InvoiceRepository()),
        ),
        
      
],
      child: MaterialApp(
        title: 'VAT Invoice Application',
        debugShowCheckedModeBanner: false,
        home: AuthenticatedScreen(),
                initialRoute: '/login',
        routes: {
          '/login': (context) => const Loginscreen(),
          '/home': (context) => const HomeScreen(),
          '/create': (context) => const CreateInvoiceScreen(),
          '/list': (context) => const InvoiceListScreen(),
        },
        theme: ThemeData(
          primaryColor: addColor.primary,
          scaffoldBackgroundColor: addColor.backgroundcolor,
          appBarTheme: const AppBarTheme(
            backgroundColor: addColor.primary,
            foregroundColor: Colors.white,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: addColor.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ),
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
  
  
   