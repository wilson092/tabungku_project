import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_theme.dart';
import '../controllers/todo_controller.dart';
import '../../../data/models/todo.dart';

class TodoFormView extends GetView<TodoController> {
  const TodoFormView({super.key});
  @override
  Widget build(BuildContext context) {
    final editing = Get.arguments is Todo;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Ubah To-do' : 'Tambah To-do')),
      body: SafeArea(
          child: Form(
              key: controller.formKey,
              child: ListView(
                  padding: const EdgeInsets.all(AppTheme.pagePadding),
                  children: [
                    Text('Detail kegiatan',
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
                            hintText: 'Contoh: Bayar tagihan'),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? 'Judul wajib diisi.'
                                : value.trim().length > 200
                                    ? 'Judul maksimal 200 karakter.'
                                    : null),
                    const SizedBox(height: 14),
                    TextFormField(
                        controller: controller.descriptionController,
                        minLines: 3,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                            labelText: 'Deskripsi', alignLabelWithHint: true)),
                    const SizedBox(height: 14),
                    TextField(
                        controller: controller.dueDateController,
                        readOnly: true,
                        decoration: const InputDecoration(
                            labelText: 'Tenggat',
                            hintText: 'Pilih tanggal',
                            prefixIcon: Icon(Icons.calendar_today_outlined)),
                        onTap: () async {
                          final date = await showDatePicker(
                              context: context,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100),
                              initialDate: DateTime.now());
                          if (date != null) {
                            controller.dueDateController.text =
                                '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                          }
                        }),
                    const SizedBox(height: 8),
                    Obx(() => SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Sudah selesai'),
                        value: controller.isCompleted.value,
                        onChanged: (value) =>
                            controller.isCompleted.value = value)),
                    const SizedBox(height: 20),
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
