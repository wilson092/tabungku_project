import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../controllers/transaction_controller.dart';
import '../../../data/models/transaction.dart';

class TransactionListView extends GetView<TransactionController> {
  const TransactionListView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Daftar Transaksi')),
        floatingActionButton: FloatingActionButton.extended(
            onPressed: () => controller.openForm(),
            icon: const Icon(Icons.add),
            label: const Text('Tambah')),
        body: SafeArea(
            child: Obx(() => RefreshIndicator(
                  onRefresh: controller.load,
                  child: controller.isLoading.value
                      ? const LoadingView()
                      : controller.errorMessage.value != null
                          ? ListView(children: [
                              SizedBox(
                                  height:
                                      MediaQuery.sizeOf(context).height * .65,
                                  child: ErrorView(
                                      message: controller.errorMessage.value!,
                                      onRetry: controller.load))
                            ])
                          : controller.items.isEmpty
                              ? ListView(children: const [
                                  SizedBox(
                                      height: 400,
                                      child: EmptyView(
                                          title: 'Belum ada transaksi',
                                          message:
                                              'Tambahkan transaksi pertamamu.',
                                          icon: Icons.receipt_long_outlined))
                                ])
                              : ListView(
                                  padding: const EdgeInsets.fromLTRB(
                                      AppTheme.pagePadding,
                                      8,
                                      AppTheme.pagePadding,
                                      96),
                                  children: [
                                      Text('Aktivitas keuangan',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge
                                              ?.copyWith(
                                                  fontWeight: FontWeight.w800)),
                                      const SizedBox(height: 6),
                                      const Text(
                                          'Catat pemasukan dan pengeluaranmu.'),
                                      const SizedBox(height: 16),
                                      for (final item in controller.items)
                                        Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 12),
                                            child: _TransactionCard(
                                                item: item,
                                                onTap: () =>
                                                    controller.openForm(item))),
                                    ]),
                ))),
      );
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.item, required this.onTap});
  final MoneyTransaction item;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final formatted = item.amount
        .toString()
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
    return Card(
        child: ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      leading: CircleAvatar(
          backgroundColor:
              (item.isIncome ? AppTheme.green : AppTheme.red).withOpacity(.1),
          child: Icon(item.isIncome ? Icons.south_west : Icons.north_east,
              color: item.isIncome ? AppTheme.green : AppTheme.red)),
      title: Text(item.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
          '${item.category} • ${item.date.toString().substring(0, 10)}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis),
      trailing: SizedBox(
          width: 100,
          child: Text('${item.isIncome ? '+' : '−'}Rp $formatted',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(
                  color: item.isIncome ? AppTheme.green : AppTheme.red,
                  fontWeight: FontWeight.w800))),
    ));
  }
}
