import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../widgets/notification_sheet.dart';
import '../widgets/transaction_form.dart';
import 'dashboard_page.dart';
import 'statistics_page.dart';
import 'transactions_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selectedIndex = 0;
  bool loading = true;
  String? error;

  List<TransactionModel> transactions = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await ApiService.getData();

      if (!mounted) return;

      setState(() {
        transactions = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  double get pemasukan => transactions
      .where((item) => item.isIncome)
      .fold(0, (sum, item) => sum + item.amount);

  double get pengeluaran => transactions
      .where((item) => !item.isIncome)
      .fold(0, (sum, item) => sum + item.amount);

  double get saldo => pemasukan - pengeluaran;

  Future<void> bukaForm({TransactionModel? item}) async {
    final result = await showModalBottomSheet<TransactionModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransactionForm(item: item),
    );

    if (result == null) return;

    try {
      if (item == null) {
        await ApiService.tambah(result);
        await NotificationService.notifyTransactionAdded(result);
      } else {
        await ApiService.edit(result);
        await NotificationService.notifyTransactionUpdated(result);
      }

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            item == null
                ? 'Transaksi berhasil ditambahkan'
                : 'Transaksi berhasil diperbarui',
          ),
          backgroundColor: hijau,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi kesalahan: $e')),
      );
    }
  }

  Future<void> hapusTransaksi(TransactionModel item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: const Text(
          'Apakah kamu yakin ingin menghapus transaksi ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ApiService.hapus(item.id);
      await NotificationService.notifyTransactionDeleted(item);
      await loadData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(
        transactions: transactions,
        saldo: saldo,
        pemasukan: pemasukan,
        pengeluaran: pengeluaran,
        onAdd: () => bukaForm(),
        onSeeAll: () => setState(() => selectedIndex = 1),
        onEdit: (item) => bukaForm(item: item),
        onDelete: hapusTransaksi,
      ),
      TransactionsPage(
        transactions: transactions,
        onAdd: () => bukaForm(),
        onEdit: (item) => bukaForm(item: item),
        onDelete: hapusTransaksi,
      ),
      StatisticsPage(
        transactions: transactions,
        pemasukan: pemasukan,
        pengeluaran: pengeluaran,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.account_balance_wallet, color: biruTua),
            SizedBox(width: 8),
            Text(
              'MyMoney',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: biruTua,
              ),
            ),
          ],
        ),
        actions: [
          ValueListenableBuilder<List<AppNotification>>(
            valueListenable: NotificationService.notificationsNotifier,
            builder: (_, items, __) {
              final unread = items.where((item) => !item.isRead).length;
              return IconButton(
                onPressed: () {
                  NotificationService.markAllAsRead();
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => const NotificationSheet(),
                  );
                },
                tooltip: 'Notifikasi',
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.notifications_outlined),
                ),
              );
            },
          ),
          IconButton(
            onPressed: loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
          IconButton(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Keluar akun?'),
                  content: const Text(
                    'Apakah kamu yakin ingin keluar dari akun ini?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Batal'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Keluar'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await AuthService.signOut();
              }
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Keluar',
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off,
                          size: 50,
                          color: merah,
                        ),
                        const SizedBox(height: 12),
                        Text(error!),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: loadData,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: IndexedStack(
                      index: selectedIndex,
                      children: pages,
                    ),
                  ),
                ),
      floatingActionButton: selectedIndex != 2 && !loading && error == null
          ? FloatingActionButton.extended(
              onPressed: () => bukaForm(),
              backgroundColor: biruTua,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Statistik',
          ),
        ],
      ),
    );
  }
}
