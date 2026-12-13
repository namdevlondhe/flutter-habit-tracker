import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habits/app/texts.dart';
import 'package:material_ui/material_ui.dart';

/// Shows [value]'s data, a spinner while it loads, or the error.
///
/// Data wins: a stream that already delivered keeps showing its last value
/// while it refreshes, so the screen never flickers back to a spinner.
class AsyncBody<T> extends StatelessWidget {
  const new({required this.value, required this.builder, super.key});

  final AsyncValue<T> value;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => switch (value) {
    AsyncValue(hasValue: true, :final T value) => builder(value),
    AsyncValue(:final error?) => _Error(error),
    _ => const Center(child: CircularProgressIndicator()),
  };
}

class _Error extends StatelessWidget {
  const new(this.error);

  final Object error;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
          const SizedBox(height: 12),
          Text(context.l10n.errorTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('$error', textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
