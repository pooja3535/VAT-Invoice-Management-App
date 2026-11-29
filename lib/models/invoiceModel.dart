import 'package:cloud_firestore/cloud_firestore.dart';

class InvoiceModel {
  final String? id;
  final String userId;
  final String invoiceNo;
  final String date;
  final int supplierId;
  final String supplierName;
  final String description;
  final double netAmount;
  final double vatRate;
  final double vatAmount;
  final double grossAmount;
  final String paidBy;

  InvoiceModel({
    this.id,
    required this.userId,
    required this.invoiceNo,
    required this.date,
    required this.supplierId,
    required this.supplierName,
    required this.description,
    required this.netAmount,
    required this.vatRate,
    required this.vatAmount,
    required this.grossAmount,
    required this.paidBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'invoiceNo': invoiceNo,
      'date': date,
      'supplierId': supplierId,
      'supplierName': supplierName,
      'description': description,
      'netAmount': netAmount,
      'vatRate': vatRate,
      'vatAmount': vatAmount,
      'grossAmount': grossAmount,
      'paidBy': paidBy,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory InvoiceModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return InvoiceModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      invoiceNo: data['invoiceNo'] ?? '',
      date: data['date'] ?? '',
      supplierId: (data['supplierId'] ?? 0).toInt(),
      supplierName: data['supplierName'] ?? '',
      description: data['description'] ?? '',
      netAmount: (data['netAmount'] ?? 0).toDouble(),
      vatRate: (data['vatRate'] ?? 0).toDouble(),
      vatAmount: (data['vatAmount'] ?? 0).toDouble(),
      grossAmount: (data['grossAmount'] ?? 0).toDouble(),
      paidBy: data['paidBy'] ?? '',
    );
  }

  
  static double calcVat(double net, double rate) => net * rate / 100;
  static double calcGross(double net, double rate) => net + calcVat(net, rate);
}