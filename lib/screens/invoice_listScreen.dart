import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vat_invoice_application/bloc/invoice_bloc.dart';
import 'package:vat_invoice_application/bloc/invoice_event.dart';
import 'package:vat_invoice_application/bloc/invoice_state.dart';

class InvoiceListScreen extends StatelessWidget {
  const InvoiceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invoices')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by invoice no or supplier...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (v) => context.read<InvoiceBloc>().add(SearchInvoices(v)),
            ),
          ),
          Expanded(
            child: BlocConsumer<InvoiceBloc, InvoiceState>(
              listener: (context, state) {
                if (state is InvoiceSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
                  context.read<InvoiceBloc>().add(LoadInvoices());
                }
              },
              builder: (context, state) {
                if (state is InvoiceLoading) return const Center(child: CircularProgressIndicator());
                if (state is InvoiceEmpty) return const Center(child: Text('No invoices found'));
                if (state is InvoiceLoaded) {
                  final list = state.filtered;
                  if (list.isEmpty) return const Center(child: Text('No results'));
                  return ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final inv = list[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          title: Text('${inv.invoiceNo} - ${inv.supplierName}'),
                          subtitle: Text('${inv.date} | Paid by ${inv.paidBy}'),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('£ ${inv.grossAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text('VAT £ ${inv.vatAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                          onTap: () {
                            // TODO: Navigate to Edit - pass inv to CreateInvoiceScreen
                          },
                          onLongPress: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Delete?'),
                                content: Text('Delete ${inv.invoiceNo}?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                  TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              context.read<InvoiceBloc>().add(DeleteInvoice(inv.id!));
                            }
                          },
                        ),
                      );
                    },
                  );
                }
                return const Center(child: Text('Something went wrong'));
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/create'),
        child: const Icon(Icons.add),
      ),
    );
  }
}