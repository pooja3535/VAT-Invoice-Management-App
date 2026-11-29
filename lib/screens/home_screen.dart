import 'package:flutter/material.dart';
import 'package:vat_invoice_application/screens/invoice_supply_screen.dart';
import 'package:vat_invoice_application/utils/colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vat_invoice_application/bloc/auth_state.dart';
import 'package:vat_invoice_application/bloc/auth_bloc.dart';
import 'package:vat_invoice_application/bloc/auth_event.dart';

class InvoiceStorage {
  static List<Map<String, dynamic>> invoices = [];
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final invoices = InvoiceStorage.invoices;
    final totalInvoices = invoices.length;
    double totalVat = 0;
    double totalAmount = 0;
    for (var inv in invoices) {
      totalVat += (inv['vatAmount'] as double? ?? 0);
      totalAmount += (inv['grandTotal'] as double? ?? 0);
    }

    return BlocListener<AuthBloc, AuthState>(
  listener: (context, state) {
    if (state is AuthUnauthenticated) {
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    }
  },
  child: Scaffold(
      backgroundColor: addColor.backgroundcolor,
      appBar: AppBar(
        title: Center(
          child: const Text(
            'Vat Invoice Application',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: addColor.text,
            ),
          ),
        ),
        backgroundColor: addColor.backgroundcolor,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: addColor.text),
            onPressed: () {
              context.read<AuthBloc>().add(LogoutRequested());
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
           
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: addColor.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: addColor.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Home Screen',
                    style: TextStyle(fontSize: 16, color: addColor.text),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'manage your invoices and suppliers',
                    style: TextStyle(fontSize: 14, color: addColor.text),
                  ),
                  const SizedBox(height: 12),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      if (state is AuthAuthenticated) {
                        return Text(
                          'Logged in as: ${state.userId.toString()}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: addColor.text,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _statCard(
                    title: 'Total Invoices',
                    value: '$totalInvoices',
                    icon: Icons.receipt_long,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statCard(
                    title: 'Total VAT',
                    value: '£ ${totalVat.toStringAsFixed(2)}',
                    icon: Icons.currency_pound,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Stats Row 2 - CORRECTED: Real data
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    title: 'Suppliers',
                    value: invoices.map((e) => e['supplierName']).toSet().length.toString(),
                    icon: Icons.store,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statCard(
                    title: 'Total Amount',
                    value: '£ ${totalAmount.toStringAsFixed(2)}',
                    icon: Icons.account_balance_wallet,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            _actionTile(
              context,
              title: 'Create New Invoice',
              subtitle: 'Add invoice with VAT calculation',
              icon: Icons.add_circle_outline,
              onTap: () async {
                //await Navigator.push(
                  //context,
                  //MaterialPageRoute(builder: (context) => const CreateInvoiceScreen()),
               // );
                // Refresh Home after coming back from Create
                (context as Element).markNeedsBuild();
              },
            ),
            _actionTile(
              context,
              title: 'View All Invoices',
              subtitle: 'See list of all invoices',
              icon: Icons.list_alt,
              onTap: () {
                //Navigator.push(
                  //context,
                 // MaterialPageRoute(builder: (context) => const InvoiceListScreen()),
               // );
              },
            ),
            _actionTile(
              context,
              title: 'Manage Suppliers',
              subtitle: 'Suppliers from API - dummyjson.com/users',
              icon: Icons.people_outline,
              onTap: () {
                Navigator.push(
               context,
                  MaterialPageRoute(builder: (context) =>  CreateInvoiceScreen()),
                );
              },
            ),
            const SizedBox(height: 20),

            const Text(
              'Recent Invoices',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // CORRECTED: Real invoices, not hardcoded ABC Traders
            if (invoices.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.receipt_long, size: 40, color: Colors.grey),
                    SizedBox(height: 8),
                    Text(
                      'No invoices yet',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tap + to create your first invoice',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              )
            else
              ...invoices.take(3).map((inv) {
                return _invoiceTile(
                  invNo: inv['invoiceNo'] ?? '',
                  supplier: inv['supplierName'] ?? '',
                  amount: '£ ${(inv['grandTotal'] as double? ?? 0).toStringAsFixed(2)}',
                  vat: 'VAT £ ${(inv['vatAmount'] as double? ?? 0).toStringAsFixed(2)} • ${inv['paidBy'] ?? ''}',
                );
              }).toList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: addColor.primary,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateInvoiceScreen()),
          );
        },
        child: const Icon(Icons.add, color: addColor.text),
      ),
    ));
  }

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: addColor.primary, size: 28),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _actionTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: addColor.primary,
          child: Icon(icon, color: addColor.primary),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget _invoiceTile({
    required String invNo,
    required String supplier,
    required String amount,
    required String vat,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: addColor.primary,
          child: const Icon(Icons.receipt, color: Colors.white, size: 20),
        ),
        title: Text(
          '$invNo - $supplier',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(vat),
        trailing: Text(
          amount,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ),
    );
  }
}