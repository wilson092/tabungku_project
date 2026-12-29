import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_theme.dart';
import '../controllers/transaction_controller.dart';
import '../../../data/models/transaction.dart';

class TransactionFormView extends GetView<TransactionController> {
  const TransactionFormView({super.key});
  @override
  Widget build(BuildContext context) {
    final editing = Get.arguments is MoneyTransaction;
    return Scaffold(
      appBar:
          AppBar(title: Text(editing ? 'Ubah Transaksi' : 'Tambah Transaksi')),
      body: SafeArea(
          child: Form(
              key: controller.formKey,
              child: ListView(
                  padding: const EdgeInsets.all(AppTheme.pagePadding),
                  children: [
                    Text('Detail transaksi',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 16),
                    TextFormField(
                        controller: controller.titleController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                            labelText: 'Judul',
                            hintText: 'Contoh: Belanja bulanan'),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Judul wajib diisi.'
                                : value.trim().length > 200
                                    ? 'Judul maksimal 200 karakter.'
                                    : null),
                    const SizedBox(height: 14),
                    TextFormField(
                        controller: controller.amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'Nominal (rupiah)',
                            hintText: 'Contoh: 50000',
                            prefixText: 'Rp '),
                        validator: (value) {
                          final amount = int.tryParse(value?.trim() ?? '');
                          return amount == null || amount <= 0
                              ? 'Nominal harus berupa bilangan bulat lebih dari 0.'
                              : null;
                        }),
                    const SizedBox(height: 14),
                    Obx(() => SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                                value: 'pemasukan',
                                label: Text('Pemasukan'),
                                icon: Icon(Icons.south_west)),
                            ButtonSegment(
                                value: 'pengeluaran',
                                label: Text('Pengeluaran'),
                                icon: Icon(Icons.north_east))
                          ],
                          selected: {controller.type.value},
                          onSelectionChanged: (value) =>
                              controller.type.value = value.first,
                        )),
                    const SizedBox(height: 14),
                    TextFormField(
                        controller: controller.categoryController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                            labelText: 'Kategori', hintText: 'Contoh: Makanan'),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Kategori wajib diisi.'
                                : value.trim().length > 100
                                    ? 'Kategori maksimal 100 karakter.'
                                    : null),
                    const SizedBox(height: 14),
                    TextFormField(
                        controller: controller.dateController,
                        readOnly: true,
                        decoration: const InputDecoration(
                            labelText: 'Tanggal',
                            hintText: 'Pilih tanggal',
                            prefixIcon: Icon(Icons.calendar_today_outlined)),
                        validator: (value) => value == null || value.isEmpty
                            ? 'Tanggal wajib dipilih.'
                            : null,
                        onTap: () async {
                          final date = await showDatePicker(
                              context: context,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                              initialDate: DateTime.now());
                          if (date != null) {
                            controller.dateController.text =
                                '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                          }
                        }),
                    const SizedBox(height: 22),
                    Obx(() => FilledButton(
                        onPressed:
                            controller.isSaving.value ? null : controller.save,
                        child: controller.isSaving.value
                            ? const CircularProgressIndicator()
                            : const Text('Simpan'))),
                  ]))),
    );
  }
}
