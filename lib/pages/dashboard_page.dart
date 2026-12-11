import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';

class DashboardPage extends StatelessWidget {
  final List<TransactionModel> transactions;
  final double saldo;
  final double pemasukan;
  final double pengeluaran;
  final VoidCallback onAdd;
  final VoidCallback onSeeAll;
  final Function(TransactionModel) onEdit;
  final Function(TransactionModel) onDelete;

  const DashboardPage({
    super.key,
    required this.transactions,
    required this.saldo,
    required this.pemasukan,
    required this.pengeluaran,
    required this.onAdd,
    required this.onSeeAll,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [biru, Color(0xFFDDF2FF)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Saldo'),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  rupiah.format(saldo),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF164B69),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Kelola keuanganmu dengan lebih mudah.',
                style: TextStyle(color: Color(0xFF315D72)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: SummaryCard(
                title: 'Pemasukan',
                amount: pemasukan,
                icon: Icons.arrow_downward,
                color: hijau,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SummaryCard(
                title: 'Pengeluaran',
                amount: pengeluaran,
                icon: Icons.arrow_upward,
                color: merah,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Transaksi Terbaru',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              child: const Text('Lihat semua'),
            ),
          ],
        ),
        if (transactions.isEmpty)
          const EmptyState()
        else
          ...transactions.take(5).map(
                (item) => TransactionTile(
                  item: item,
                  onEdit: () => onEdit(item),
                  onDelete: () => onDelete(item),
                ),
              ),
        const SizedBox(height: 80),
      ],
    );
  }
}
