import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/error_view.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Beranda'), actions: [
          IconButton(
              tooltip: 'Keluar',
              onPressed: controller.logout,
              icon: const Icon(Icons.logout_rounded))
        ]),
        body: SafeArea(
            child: Obx(() => controller.isLoading.value
                ? const Center(child: CircularProgressIndicator())
                : controller.errorMessage.value != null
                    ? Center(
                        child: ErrorView(
                            message: controller.errorMessage.value!,
                            onRetry: controller.refreshData))
                    : RefreshIndicator(
                        onRefresh: controller.refreshData,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(AppTheme.pagePadding),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Ringkasan keuangan',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                            fontWeight: FontWeight.w800)),
                                const SizedBox(height: 14),
                                _BalanceCard(amount: controller.balance),
                                const SizedBox(height: 14),
                                LayoutBuilder(builder: (context, constraints) {
                                  final compact = constraints.maxWidth < 370;
                                  final cards = [
                                    _SummaryCard(
                                        title: 'Pemasukan',
                                        amount: controller.formattedIncome,
                                        icon: Icons.south_west_rounded,
                                        color: AppTheme.green),
                                    _SummaryCard(
                                        title: 'Pengeluaran',
                                        amount: controller.formattedExpense,
                                        icon: Icons.north_east_rounded,
                                        color: AppTheme.red),
                                  ];
                                  return compact
                                      ? Column(children: [
                                          for (final card in cards)
                                            Padding(
                                                padding: const EdgeInsets.only(
                                                    bottom: 12),
                                                child: card)
                                        ])
                                      : Row(children: [
                                          Expanded(child: cards[0]),
                                          const SizedBox(width: 12),
                                          Expanded(child: cards[1])
                                        ]);
                                }),
                                Card(
                                    child: ListTile(
                                  leading: const CircleAvatar(
                                      backgroundColor: Color(0xFFEAF3F1),
                                      child: Icon(Icons.checklist_rounded,
                                          color: AppTheme.primary)),
                                  title: const Text('To-do belum selesai'),
                                  subtitle: Text(
                                      '${controller.pendingTodos} tugas menunggu'),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: controller.openTodos,
                                )),
                                const SizedBox(height: 22),
                                Text('Kelola data',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                            fontWeight: FontWeight.w800)),
                                const SizedBox(height: 12),
                                _NavigationCard(
                                    title: 'Daftar To-do',
                                    subtitle: 'Rencana dan tenggat kegiatan',
                                    icon: Icons.checklist_rounded,
                                    onTap: controller.openTodos),
                                const SizedBox(height: 12),
                                _NavigationCard(
                                    title: 'Daftar Transaksi',
                                    subtitle: 'Catat pemasukan dan pengeluaran',
                                    icon: Icons.receipt_long_rounded,
                                    onTap: controller.openTransactions),
                              ]),
                        )))),
      );
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.amount});
  final String amount;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryDark]),
            borderRadius: BorderRadius.circular(AppTheme.cardRadius)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Total saldo', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Text(amount,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          const Row(children: [
            Icon(Icons.savings_outlined, color: Colors.white70, size: 18),
            SizedBox(width: 6),
            Flexible(
                child: Text('Semangat mencapai target tabunganmu!',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white70)))
          ])
        ]),
      );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard(
      {required this.title,
      required this.amount,
      required this.icon,
      required this.color});
  final String title;
  final String amount;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Card(
          child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          CircleAvatar(
              backgroundColor: color.withOpacity(.1),
              child: Icon(icon, color: color)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(amount,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ])),
        ]),
      ));
}

class _NavigationCard extends StatelessWidget {
  const _NavigationCard(
      {required this.title,
      required this.subtitle,
      required this.icon,
      required this.onTap});
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
          child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
            backgroundColor: const Color(0xFFEAF3F1),
            child: Icon(icon, color: AppTheme.primary)),
        title: Text(title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ));
}
