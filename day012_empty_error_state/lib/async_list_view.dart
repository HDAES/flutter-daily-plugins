import 'package:flutter/material.dart';

enum ListStatus { loading, empty, error, data }

ListStatus listStatus<T>(AsyncSnapshot<List<T>> snapshot) {
  if (snapshot.connectionState != ConnectionState.done) {
    return ListStatus.loading;
  }
  if (snapshot.hasError) return ListStatus.error;
  return (snapshot.data ?? <T>[]).isEmpty
      ? ListStatus.empty
      : ListStatus.data;
}

class AsyncListView<T> extends StatelessWidget {
  const AsyncListView({
    super.key,
    required this.future,
    required this.onRetry,
    required this.itemBuilder,
  });

  final Future<List<T>> future;
  final VoidCallback onRetry;
  final Widget Function(BuildContext, T) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: future,
      builder: (context, snapshot) {
        final status = listStatus(snapshot);
        final Widget child;
        switch (status) {
          case ListStatus.loading:
            child = const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading...'),
                ],
              ),
            );
          case ListStatus.empty:
            child = const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_outlined, size: 64),
                  SizedBox(height: 12),
                  Text('No items yet'),
                ],
              ),
            );
          case ListStatus.error:
            child = Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 64),
                  const SizedBox(height: 12),
                  const Text('Unable to load items'),
                  const SizedBox(height: 12),
                  Semantics(
                    identifier: 'retry',
                    child: FilledButton(
                      onPressed: onRetry,
                      child: const Text('Retry'),
                    ),
                  ),
                ],
              ),
            );
          case ListStatus.data:
            final items = snapshot.data!;
            child = ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) =>
                  itemBuilder(context, items[index]),
            );
        }
        return Semantics(
          identifier: 'status-${status.name}',
          explicitChildNodes: true,
          container: true,
          child: child,
        );
      },
    );
  }
}
