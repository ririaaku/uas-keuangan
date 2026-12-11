import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';
import '../widgets/summary_card.dart';

class StatisticsPage extends StatelessWidget {
  final List<TransactionModel> transactions;
  final double pemasukan;
  final double pengeluaran;

  const StatisticsPage({
    super.key,
    required this.transactions,
    required this.pemasukan,
    required this.pengeluaran,
  });

  Map<String, double> get kategori {
    final Map<String, double> result = {};

    for (final item in transactions.where((e) => !e.isIncome)) {
      result[item.category] = (result[item.category] ?? 0) + item.amount;
    }

    return result;
  }

  List<double> get dataBulanan {
    final now = DateTime.now();

    return List.generate(6, (index) {
      final month = DateTime(now.year, now.month - 5 + index);

      return transactions
          .where(
            (item) =>
                !item.isIncome &&
                item.date.month == month.month &&
                item.date.year == month.year,
          )
          .fold(0.0, (sum, item) => sum + item.amount);
    });
  }

  @override
  Widget build(BuildContext context) {
    final categories = kategori.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final colors = [
      biruTua,
      hijau,
      merah,
      Colors.orange,
      Colors.purple,
      Colors.teal,
    ];

    final maxValue = dataBulanan.fold<double>(
      0,
      (previous, value) => value > previous ? value : previous,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Statistik Keuangan',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: SummaryCard(
                title: 'Pemasukan',
                amount: pemasukan,
                icon: Icons.trending_up,
                color: hijau,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SummaryCard(
                title: 'Pengeluaran',
                amount: pengeluaran,
                icon: Icons.trending_down,
                color: merah,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),

        // GRAFIK BULANAN
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Grafik Pengeluaran Bulanan',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 220,
                child: BarChart(
                  BarChartData(
                    maxY: maxValue == 0 ? 100 : maxValue * 1.2,
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final now = DateTime.now();
                            final month = DateTime(
                              now.year,
                              now.month - 5 + value.toInt(),
                            );

                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                bulanIndonesia(month),
                                style: const TextStyle(fontSize: 11),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: List.generate(6, (index) {
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: dataBulanan[index],
                            color: biruTua,
                            width: 20,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // KATEGORI PENGELUARAN
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pengeluaran Berdasarkan Kategori',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              if (categories.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Belum ada data pengeluaran'),
                  ),
                )
              else ...[
                SizedBox(
                  height: 190,
                  child: PieChart(
                    PieChartData(
                      sections: List.generate(
                        categories.length,
                        (index) => PieChartSectionData(
                          value: categories[index].value,
                          color: colors[index % colors.length],
                          title: '',
                          radius: 65,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ...List.generate(categories.length, (index) {
                  final item = categories[index];

                  final percentage =
                      pengeluaran == 0 ? 0.0 : item.value / pengeluaran * 100;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: colors[index % colors.length],
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(item.key)),
                        Text(
                          '${percentage.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          rupiah.format(item.value),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}
