import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_cubit.dart';

class TaskSearchField extends StatefulWidget {
  const TaskSearchField({super.key});

  @override
  State<TaskSearchField> createState() => _TaskSearchFieldState();
}

class _TaskSearchFieldState extends State<TaskSearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: context.read<TaskCubit>().state.searchQuery,
  );

  bool get _hasText => _controller.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    context.read<TaskCubit>().search('');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return TextField(
      controller: _controller,
      onChanged: context.read<TaskCubit>().search,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search tasks…',
        prefixIcon: Icon(
          Icons.search_rounded,
          color: _hasText ? cs.primary : null,
        ),
        suffixIcon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: _hasText
              ? IconButton(
                  key: const ValueKey('clear'),
                  tooltip: 'Clear',
                  icon: const Icon(Icons.cancel_rounded),
                  iconSize: 18,
                  onPressed: _clear,
                )
              : const SizedBox.shrink(key: ValueKey('empty')),
        ),
      ),
    );
  }
}
