import 'package:day010_double_back_exit/double_back_exit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('first back is blocked; second within window permits exit', () {
    var elapsed = Duration.zero;
    final gate = DoubleBackExitGate(now: () => elapsed);
    expect(gate.registerBack(), isFalse);
    elapsed = const Duration(milliseconds: 1999);
    expect(gate.registerBack(), isTrue);
    expect(gate.registerBack(), isFalse);
  });

  test('exact boundary starts a new confirmation window', () {
    var elapsed = Duration.zero;
    final gate = DoubleBackExitGate(now: () => elapsed);
    expect(gate.registerBack(), isFalse);
    elapsed = const Duration(seconds: 2);
    expect(gate.registerBack(), isFalse);
    elapsed += const Duration(milliseconds: 500);
    expect(gate.registerBack(), isTrue);
  });

  test('late back never exits on its own', () {
    var elapsed = Duration.zero;
    final gate = DoubleBackExitGate(now: () => elapsed);
    expect(gate.registerBack(), isFalse);
    elapsed = const Duration(seconds: 10);
    expect(gate.registerBack(), isFalse);
  });

  test('reset cancels a pending confirmation', () {
    final gate = DoubleBackExitGate(now: () => Duration.zero);
    expect(gate.registerBack(), isFalse);
    gate.reset();
    expect(gate.registerBack(), isFalse);
  });
}
