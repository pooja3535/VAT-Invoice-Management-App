import 'package:vat_invoice_application/models/invoiceModel.dart';

abstract class InvoiceState {}
class InvoiceInitial extends InvoiceState {}
class InvoiceLoading extends InvoiceState {}
class InvoiceLoaded extends InvoiceState {
  final List<InvoiceModel> invoices;
  final List<InvoiceModel> filtered;
  InvoiceLoaded(this.invoices, {List<InvoiceModel>? filtered}) : filtered = filtered ?? invoices;
}
class InvoiceSaving extends InvoiceState {}
class InvoiceSuccess extends InvoiceState {
  final String message;
  InvoiceSuccess(this.message);
}
class InvoiceError extends InvoiceState {
  final String message;
  InvoiceError(this.message);
}
class InvoiceEmpty extends InvoiceState {}