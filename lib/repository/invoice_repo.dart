import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:vat_invoice_application/models/invoiceModel.dart';
class InvoiceRepository {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  CollectionReference get _col => _db.collection('invoices');

  Future<bool> isDuplicate(String invoiceNo, int supplierId, {String? excludeId}) async {
    final q = await _col
        .where('userId', isEqualTo: _uid)
        .where('invoiceNo', isEqualTo: invoiceNo)
        .where('supplierId', isEqualTo: supplierId)
        .get();
    if (excludeId == null) return q.docs.isNotEmpty;
    return q.docs.any((d) => d.id != excludeId);
  }

  Future<void> addInvoice(InvoiceModel inv) async {
    await _col.add(inv.toMap());
  }

  Future<void> updateInvoice(InvoiceModel inv) async {
    await _col.doc(inv.id).update(inv.toMap());
  }

  Future<void> deleteInvoice(String id) async {
    await _col.doc(id).delete();
  }

  Stream<List<InvoiceModel>> streamInvoices() {
    return _col.where('userId', isEqualTo: _uid).snapshots().map(
      (s) => s.docs.map((d) => InvoiceModel.fromDoc(d)).toList(),
    );
  }
}