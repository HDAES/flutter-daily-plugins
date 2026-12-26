import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'delivery_route.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DemoApp());
  if (const bool.fromEnvironment('DEMO_CAPTURE')) {
    SemanticsBinding.instance.ensureSemantics();
  }
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const OrderPage(),
      );
}

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  Delivery _delivery = Delivery.standard;
  String _outcome = 'ready';
  bool _opening = false;

  Future<void> _edit() async {
    if (_opening) return;
    setState(() => _opening = true);
    final result = await chooseDelivery(
      context,
      DeliveryArgs(orderId: 'A-018', current: _delivery),
    );
    if (!mounted) return;
    setState(() {
      _opening = false;
      if (result != null) _delivery = result;
      _outcome = result == null ? 'cancelled' : 'confirmed';
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Flutter Tips · Day 018')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Typed route results',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              const Text('Pass arguments in. Return a result out.'),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('ORDER A-018'),
                      const SizedBox(height: 12),
                      Semantics(
                        identifier: 'delivery-${_delivery.name}',
                        child: Text('Delivery: ${_delivery.label}',
                            style: Theme.of(context).textTheme.headlineSmall),
                      ),
                      const SizedBox(height: 12),
                      Semantics(
                        identifier: 'outcome-$_outcome',
                        liveRegion: true,
                        child: Text('Result: $_outcome'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                identifier: 'edit-delivery',
                child: FilledButton(
                  onPressed: _opening ? null : _edit,
                  child: const Text('Change delivery'),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Cancel or back keeps the previous selection.'),
            ],
          ),
        ),
      );
}
