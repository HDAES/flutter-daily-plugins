import 'package:flutter/material.dart';

enum Delivery {
  standard('Standard'),
  express('Express');

  const Delivery(this.label);
  final String label;
}

class DeliveryArgs {
  const DeliveryArgs({required this.orderId, required this.current});
  final String orderId;
  final Delivery current;
}

/// A null result means the user left without confirming.
Future<Delivery?> chooseDelivery(
  BuildContext context,
  DeliveryArgs args,
) {
  return Navigator.of(context).push<Delivery>(
    MaterialPageRoute<Delivery>(
      builder: (_) => DeliveryPage(args: args),
    ),
  );
}

class DeliveryPage extends StatelessWidget {
  const DeliveryPage({super.key, required this.args});
  final DeliveryArgs args;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Choose delivery')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Semantics(
                identifier: 'order-argument',
                child: Text('Order: ${args.orderId}'),
              ),
              const SizedBox(height: 12),
              Semantics(
                identifier: 'argument-${args.current.name}',
                child: Text('Current: ${args.current.label}'),
              ),
              const SizedBox(height: 24),
              for (final option in Delivery.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Semantics(
                    identifier: 'choose-${option.name}',
                    child: FilledButton(
                      onPressed: () =>
                          Navigator.of(context).pop<Delivery>(option),
                      child: Text('Select ${option.label}'),
                    ),
                  ),
                ),
              Semantics(
                identifier: 'cancel',
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop<Delivery>(),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ),
      );
}
