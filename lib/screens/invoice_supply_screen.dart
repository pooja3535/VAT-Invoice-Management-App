import 'package:flutter/material.dart';
import 'package:vat_invoice_application/utils/colors.dart';

class CreateInvoiceScreen extends StatefulWidget {
  const CreateInvoiceScreen({super.key});

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final supplierController = TextEditingController();
  final itemController = TextEditingController(text: 'Product 1');
  final qtyController = TextEditingController(text: '1');
  final priceController = TextEditingController(text: '1000');
  final _dateController = TextEditingController(text: '');

  double vatPercent = 18; // VAT
  double subTotal = 1000;
  double vatAmount = 180;
  double grandTotal = 1180;

  void calculate() {
    double qty = double.tryParse(qtyController.text) ?? 0;
    double price = double.tryParse(priceController.text) ?? 0;
    double sub = qty * price;
    double vat = sub * vatPercent / 100;
    setState(() {
      subTotal = sub;
      vatAmount = vat;
      grandTotal = sub + vat;
    });
  }
Future<void> _pickDate(BuildContext context) async {
  final DateTime? picked = await showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
  );
  if (picked != null) {
    _dateController.text = '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
  }
}

  @override
  void initState() {
    super.initState();
    qtyController.addListener(calculate);
    priceController.addListener(calculate);
  }
  @override
  void dispose() {
    supplierController.dispose();
    itemController.dispose();
    qtyController.dispose();
    priceController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: addColor.backgroundcolor,
      appBar: AppBar(
        title: const Text(
          'Create Invoice',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: addColor.text),
        ),
        backgroundColor: addColor.backgroundcolor,
        iconTheme: const IconThemeData(color: addColor.text),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Supplier
            _label('Supplier Name'),
            _textField(supplierController, 'e.g. ABC Traders'),
            const SizedBox(height: 16),

            
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Invoice No'),
                      _textField(TextEditingController(text: 'INV-004'), 'INV-004'),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child:Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    _label('Date'),
    TextFormField(
      controller: _dateController,
      readOnly: true, 
      onTap: () => _pickDate(context),
      decoration: InputDecoration(
        hintText: '28-11-2026',
        suffixIcon: const Icon(Icons.calendar_today),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  ],
),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Item Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            _label('Item Name'),
            _textField(itemController, 'Item Name'),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Qty'),
                      _textField(qtyController, '1', isNumber: true),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Price (₹)'),
                      _textField(priceController, '1000', isNumber: true),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // VAT Selector
            _label('VAT %'),
            Row(
              children: [0.0, 5.0, 12.0, 18.0, 28.0].map((v) {
                bool selected = vatPercent == v;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${v.toInt()}%'),
                    selected: selected,
                    selectedColor: addColor.primary,
                    labelStyle: TextStyle(color: selected ? Colors.white : Colors.black),
                    onSelected: (_) {
                      setState(() => vatPercent = v);
                      calculate();
                    },
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _summaryRow('Sub Total', '₹ ${subTotal.toStringAsFixed(2)}'),
                  const SizedBox(height: 8),
                  _summaryRow('VAT ($vatPercent%)', '₹ ${vatAmount.toStringAsFixed(2)}'),
                  const Divider(height: 24),
                  _summaryRow('Grand Total', '₹ ${grandTotal.toStringAsFixed(2)}', isBold: true),
                ],
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: addColor.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Invoice Saved! Total ₹ ${grandTotal.toStringAsFixed(2)}')),
                  );
                  Navigator.pop(context);
                },
                child: const Text(
                  'Save Invoice',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
    );
  }

  Widget _textField(TextEditingController controller, String hint, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 15, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(fontSize: 15, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }
}