//import 'package:flutter_test/flutter_test.dart';
//import 'package:vat_invoice_application/models/invoiceModel.dart';

/*void main() {
  test('VAT 20% on £100 = £20, Gross £120', () {
    expect(InvoiceModel.calcVat(100, 20), 20);
    expect(InvoiceModel.calcGross(100, 20), 120);
  });
  test('VAT 5% on £125.50 = £6.275, Gross £131.775', () {
    expect(InvoiceModel.calcVat(125.50, 5), closeTo(6.275, 0.001));
    expect(InvoiceModel.calcGross(125.50, 5), closeTo(131.775, 0.001));
  });
}




/// firestore emulator: firebase emulators:start --only firestore
/// rules_version = '2';
/*service cloud.firestore {
  match /databases/{database}/documents {
    match /invoices/{invoiceId} {
      allow read: if request.auth != null && request.auth.uid == resource.data.userId;
      allow create: if request.auth != null && request.auth.uid == request.resource.data.userId;
      allow update, delete: if request.auth != null && request.auth.uid == resource.data.userId;
    }
  }
}