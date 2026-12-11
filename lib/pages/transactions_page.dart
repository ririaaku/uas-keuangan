import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../widgets/empty_state.dart';
import '../widgets/transaction_tile.dart';

class TransactionsPage extends StatefulWidget {
  final List<TransactionModel> transactions;
  final VoidCallback onAdd;
  final Function(TransactionModel) onEdit;
  final Function(TransactionModel) onDelete;

  const TransactionsPage({
    super.key,
    required this.transactions,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  String filter = 'Semua';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.transactions.where((item) {
      if (filter == 'Pemasukan') return item.isIncome;
      if (filter == 'Pengeluaran') return !item.isIncome;
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Riwayat Transaksi',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  'Semua',
                  'Pemasukan',
                  'Pengeluaran',
                ].map((value) {
                  return ChoiceChip(
                    label: Text(value),
                    selected: filter == value,
                    onSelected: (_) {
                      setState(() => filter = value);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: 80),
                  child: EmptyState(),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];

                    return TransactionTile(
                      item: item,
                      onEdit: () => widget.onEdit(item),
                      onDelete: () => widget.onDelete(item),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
