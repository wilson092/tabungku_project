import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../controllers/todo_controller.dart';
import '../../../data/models/todo.dart';

class TodoListView extends GetView<TodoController> {
  const TodoListView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Daftar To-do')),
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
                                          title: 'Belum ada to-do',
                                          message:
                                              'Tambahkan rencana pertamamu.',
                                          icon: Icons.checklist_rounded))
                                ])
                              : ListView(
                                  padding: const EdgeInsets.fromLTRB(
                                      AppTheme.pagePadding,
                                      8,
                                      AppTheme.pagePadding,
                                      96),
                                  children: [
                                      Text('Rencana kegiatan',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge
                                              ?.copyWith(
                                                  fontWeight: FontWeight.w800)),
                                      const SizedBox(height: 6),
                                      const Text(
                                          'Kelola hal yang ingin kamu selesaikan.'),
                                      const SizedBox(height: 16),
                                      for (final item in controller.items)
                                        Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 12),
                                            child: _TodoCard(
                                                item: item,
                                                onTap: () =>
                                                    controller.openForm(item))),
                                    ]),
                ))),
      );
}

class _TodoCard extends StatelessWidget {
  const _TodoCard({required this.item, required this.onTap});
  final Todo item;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
          child: ListTile(
        onTap: onTap,
        leading: Icon(
            item.completed ? Icons.check_circle : Icons.radio_button_unchecked,
            color: item.completed ? AppTheme.green : AppTheme.primary),
        title: Text(item.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
            [
              if (item.description.isNotEmpty) item.description,
              if (item.dueDate != null)
                'Tenggat: ${item.dueDate.toString().substring(0, 10)}'
            ].join('\n'),
            maxLines: 3,
            overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.edit_outlined, size: 19),
      ));
}
