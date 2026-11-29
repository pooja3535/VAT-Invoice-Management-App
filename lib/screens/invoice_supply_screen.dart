import 'package:flutter/material.dart';
import 'package:vat_invoice_application/models/supply_model.dart';
import 'package:vat_invoice_application/utils/colors.dart';
import '../services/api.dart';

class CreateInvoiceScreen extends StatefulWidget {
  const CreateInvoiceScreen({super.key});
  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final invoiceNoController = TextEditingController();
  final dateController = TextEditingController();
  final descController = TextEditingController();
  final netController = TextEditingController();

  final ApiService _api = ApiService();
  List<SupplierModel> suppliers = [];
  SupplierModel? selectedSupplier;
  bool isLoadingSuppliers = true;
  String? supplierError;

  double vatPercent = 20;
  double vatAmount = 0;
  double grossAmount = 0;
  String paidBy = 'Bank Transfer';
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
    netController.addListener(calculate);
  }

  Future<void> _loadSuppliers() async {
    setState(() { isLoadingSuppliers = true; supplierError = null; });
    try {
      final data = await _api.fetchSuppliers();
      setState(() { suppliers = data; isLoadingSuppliers = false; });
    } catch (e) {
      setState(() { supplierError = e.toString(); isLoadingSuppliers = false; });
    }
  }

  void calculate() {
    double net = double.tryParse(netController.text) ?? 0;
    double vat = net * vatPercent / 100;
    setState(() { vatAmount = vat; grossAmount = net + vat; });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      dateController.text =
          '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
    }
  }

  @override
  void dispose() {
    invoiceNoController.dispose();
    dateController.dispose();
    descController.dispose();
    netController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: addColor.backgroundcolor,
      appBar: AppBar(
        title: const Text('Create Invoice', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        backgroundColor: addColor.backgroundcolor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('Invoice Number '),
              _field(invoiceNoController, 'e.g. INV-001', validator: (v) => v!.isEmpty ? 'Required' : null),
              const SizedBox(height: 16),

              _label('Invoice Date '),
              TextFormField(
                controller: dateController, readOnly: true, onTap: _pickDate,
                validator: (v) => v!.isEmpty ? 'Select date' : null,
                decoration: InputDecoration(hintText: '28-11-2026', suffixIcon: const Icon(Icons.calendar_today), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
              ),
              const SizedBox(height: 16),

           
              _label('Supplier  (from DummyJSON API)'),
              if (isLoadingSuppliers)
                const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
              else if (supplierError != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red)),
                  child: Row(children: [
                    Expanded(child: Text(supplierError!, style: const TextStyle(color: Colors.red, fontSize: 13))),
                    TextButton(onPressed: _loadSuppliers, child: const Text('Retry')),
                  ]),
                )
              else if (suppliers.isEmpty)
                const Text('No suppliers found')
              else
                DropdownButtonFormField<SupplierModel>(
                  value: selectedSupplier,
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.white),
                  hint: const Text('Select Supplier'),
                  items: suppliers.map((s) => DropdownMenuItem(value: s, child: Text(s.fullName))).toList(),
                  onChanged: (v) => setState(() => selectedSupplier = v),
                  validator: (v) => v == null ? 'Select supplier' : null,
                ),
              const SizedBox(height: 16),

              _label('Description (Optional)'),
              _field(descController, 'e.g. Office supplies'),
              const SizedBox(height: 16),

              _label('Net Amount (£) '),
              _field(netController, 'e.g. 100.00', isNumber: true, validator: (v) {
                if (v!.isEmpty) return 'Required';
                final n = double.tryParse(v);
                if (n == null) return 'Enter valid amount';
                if (n < 0) return 'Negative not allowed';
                return null;
              }),
              const SizedBox(height: 16),

              _label('VAT %'),
              Row(children: [0.0, 5.0, 20.0].map((v) {
                bool sel = vatPercent == v;
                return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
                  label: Text('${v.toInt()}%'), selected: sel, selectedColor: addColor.primary,
                  labelStyle: TextStyle(color: sel ? Colors.white : Colors.black),
                  onSelected: (_) { setState(() => vatPercent = v); calculate(); },
                ));
              }).toList()),
              const SizedBox(height: 16),

              _label('Paid By '),
              DropdownButtonFormField<String>(
                value: paidBy,
                decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), filled: true, fillColor: Colors.white),
                items: ['Bank Transfer', 'Credit Card', 'Cash', 'Other'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => paidBy = v!),
              ),
              const SizedBox(height: 20),

              // Summary - GBP
              Container(
                width: double.infinity, padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: Column(children: [
                  _row('Net Amount', '£ ${ (double.tryParse(netController.text) ?? 0).toStringAsFixed(2)}'),
                  const SizedBox(height: 8),
                  _row('VAT ($vatPercent%)', '£ ${vatAmount.toStringAsFixed(2)}'),
                  const Divider(height: 24),
                  _row('Gross Amount', '£ ${grossAmount.toStringAsFixed(2)}', bold: true),
                ]),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity, height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: addColor.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  onPressed: isSaving ? null : () {
                    if (!_formKey.currentState!.validate()) return;
                   
                    setState(() => isSaving = true);
                   
                  },
                  child: isSaving ? const CircularProgressIndicator(color: Colors.white) : const Text('Save Invoice', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)));
  Widget _field(TextEditingController c, String h, {bool isNumber = false, String? Function(String?)? validator}) {
    return TextFormField(controller: c, keyboardType: isNumber ? TextInputType.number : TextInputType.text, validator: validator,
      decoration: InputDecoration(hintText: h, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)));
  }
  Widget _row(String l, String v, {bool bold = false}) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(l, style: TextStyle(fontSize: 15, fontWeight: bold ? FontWeight.bold : FontWeight.normal)), Text(v, style: TextStyle(fontSize: 15, fontWeight: bold ? FontWeight.bold : FontWeight.normal))]);
}