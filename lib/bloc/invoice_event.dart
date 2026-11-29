import 'package:vat_invoice_application/models/invoiceModel.dart';

abstract class InvoiceEvent {}
class LoadInvoices extends InvoiceEvent {}
class AddInvoice extends InvoiceEvent {
  final InvoiceModel invoice;
  AddInvoice(this.invoice);
}
class UpdateInvoice extends InvoiceEvent {
  final InvoiceModel invoice;
  UpdateInvoice(this.invoice);
}
class DeleteInvoice extends InvoiceEvent {
  final String id;
  DeleteInvoice(this.id);
}
class SearchInvoices extends InvoiceEvent {
  final String query;
  SearchInvoices(this.query);
}