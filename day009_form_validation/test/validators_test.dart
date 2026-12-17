import 'package:day009_form_validation/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('required trims whitespace and rejects null', () {
    expect(Validators.requiredText(null), 'Required');
    expect(Validators.requiredText('  '), 'Required');
    expect(Validators.requiredText(' Leo '), isNull);
  });

  test('email checks basic shape, not deliverability', () {
    expect(Validators.email(''), 'Required');
    expect(Validators.email('not-an-email'), 'Invalid email');
    expect(Validators.email('a@b'), 'Invalid email');
    expect(Validators.email('a b@example.com'), 'Invalid email');
    expect(Validators.email(' leo@example.com '), isNull);
  });

  test('mainland mobile requires 11 ASCII digits and prefix', () {
    expect(Validators.mainlandMobile(null), 'Required');
    expect(Validators.mainlandMobile('12345678901'), 'Invalid CN mobile');
    expect(Validators.mainlandMobile('1990000000'), 'Invalid CN mobile');
    expect(Validators.mainlandMobile('1990000000a'), 'Invalid CN mobile');
    expect(Validators.mainlandMobile('19900000000'), isNull);
  });

  test('password keeps spaces and checks Unicode code point length', () {
    expect(Validators.password('        '), 'Required');
    expect(Validators.password('1234567'), 'At least 8 characters');
    expect(Validators.password('12345678'), isNull);
    expect(Validators.password('1234567 '), isNull);
    expect(Validators.password('😀😀😀😀'), 'At least 8 characters');
  });
}
