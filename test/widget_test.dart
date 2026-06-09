import 'package:flutter_test/flutter_test.dart';
import 'package:tripmuse/theme/app_theme.dart';

void main() {
  test('AppTheme defines primary color', () {
    expect(AppTheme.primary, isNotNull);
  });
}
