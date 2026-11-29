import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vat_invoice_application/repository/invoice_repo.dart';
import 'invoice_event.dart';
import 'invoice_state.dart';

class InvoiceBloc extends Bloc<InvoiceEvent, InvoiceState> {
  final InvoiceRepository repo;
  InvoiceBloc(this.repo) : super(InvoiceInitial()) {
    on<LoadInvoices>((event, emit) async {
      emit(InvoiceLoading());
      await emit.forEach(repo.streamInvoices(), onData: (list) {
        if (list.isEmpty) return InvoiceEmpty();
        return InvoiceLoaded(list);
      }, onError: (e, _) => InvoiceError(e.toString()));
    });

    on<AddInvoice>((event, emit) async {
      emit(InvoiceSaving());
      try {
        final dup = await repo.isDuplicate(event.invoice.invoiceNo, event.invoice.supplierId);
        if (dup) {
          emit(InvoiceError('Invoice number already exists for this supplier'));
          return;
        }
        await repo.addInvoice(event.invoice);
        emit(InvoiceSuccess('Invoice saved successfully'));
      } catch (e) {
        emit(InvoiceError(e.toString()));
      }
    });

    on<UpdateInvoice>((event, emit) async {
      emit(InvoiceSaving());
      try {
        final dup = await repo.isDuplicate(event.invoice.invoiceNo, event.invoice.supplierId, excludeId: event.invoice.id);
        if (dup) { emit(InvoiceError('Invoice number already exists for this supplier')); return; }
        await repo.updateInvoice(event.invoice);
        emit(InvoiceSuccess('Invoice updated successfully'));
      } catch (e) { emit(InvoiceError(e.toString())); }
    });

    on<DeleteInvoice>((event, emit) async {
      try {
        await repo.deleteInvoice(event.id);
        emit(InvoiceSuccess('Invoice deleted'));
      } catch (e) { emit(InvoiceError(e.toString())); }
    });

    on<SearchInvoices>((event, emit) {
      final current = state;
      if (current is InvoiceLoaded) {
        final q = event.query.toLowerCase();
        final filtered = current.invoices.where((i) =>
          i.invoiceNo.toLowerCase().contains(q) ||
          i.supplierName.toLowerCase().contains(q)).toList();
        emit(InvoiceLoaded(current.invoices, filtered: filtered));
      }
    });
  }
}