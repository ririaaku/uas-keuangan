import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';

class TransactionForm extends StatefulWidget {
  final TransactionModel? item;

  const TransactionForm({
    super.key,
    this.item,
  });

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController amountController;
  late TextEditingController noteController;

  String type = 'expense';
  String category = 'Makan & Minum';
  DateTime date = DateTime.now();

  final List<String> expenseCategories = [
    'Makan & Minum',
    'Transportasi',
    'Kuliah & Buku',
    'Hiburan',
    'Kos & Tagihan',
    'Lainnya',
  ];

  final List<String> incomeCategories = [
    'Uang Saku',
    'Tabungan',
    'Beasiswa',
    'Gaji',
    'Bonus',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();

    final item = widget.item;

    amountController = TextEditingController(
      text: item == null ? '' : item.amount.toStringAsFixed(0),
    );

    noteController = TextEditingController(
      text: item?.note ?? '',
    );

    if (item != null) {
      type = item.type;
      category = item.category;
      date = item.date;
    }
  }

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> pilihTanggal() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('id', 'ID'),
    );

    if (selected != null) {
      setState(() => date = selected);
    }
  }

  void simpan() {
    if (!formKey.currentState!.validate()) return;

    final amount = double.tryParse(
      amountController.text.replaceAll('.', '').replaceAll(',', '.'),
    );

    if (amount == null || amount <= 0) return;

    final result = TransactionModel(
      id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      amount: amount,
      category: category,
      note: noteController.text.trim(),
      date: date,
    );

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final categories = type == 'income' ? incomeCategories : expenseCategories;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: const BoxDecoration(
              color: background,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                Center(
                  child: Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.item == null ? 'Tambah Transaksi' : 'Edit Transaksi',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                const Text('Jenis Transaksi'),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'income',
                      label: Text('Pemasukan'),
                      icon: Icon(Icons.arrow_downward),
                    ),
                    ButtonSegment(
                      value: 'expense',
                      label: Text('Pengeluaran'),
                      icon: Icon(Icons.arrow_upward),
                    ),
                  ],
                  selected: {type},
                  onSelectionChanged: (value) {
                    setState(() {
                      type = value.first;
                      category = type == 'income'
                          ? incomeCategories.first
                          : expenseCategories.first;
                    });
                  },
                ),
                const SizedBox(height: 16),
                const Text('Nominal'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    prefixText: 'Rp ',
                    hintText: 'Contoh: 25000',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                  validator: (value) {
                    final amount = double.tryParse(
                      (value ?? '').replaceAll('.', '').replaceAll(',', '.'),
                    );

                    if (amount == null || amount <= 0) {
                      return 'Masukkan nominal yang benar';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                const Text('Kategori'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey(type),
                  initialValue: categories.contains(category)
                      ? category
                      : categories.first,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: categories.map((item) {
                    return DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => category = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                const Text('Tanggal'),
                const SizedBox(height: 8),
                InkWell(
                  onTap: pilihTanggal,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month,
                          color: biruTua,
                        ),
                        const SizedBox(width: 10),
                        Text(tanggalIndonesia(date)),
                        const Spacer(),
                        const Icon(Icons.edit_calendar),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Catatan'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: noteController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Makan siang',
                    prefixIcon: Icon(Icons.edit_note),
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: simpan,
                    icon: const Icon(Icons.save),
                    label: const Text('Simpan Transaksi'),
                    style: FilledButton.styleFrom(
                      backgroundColor: biruTua,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(15),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    ),
    ),
    );
  }
}
