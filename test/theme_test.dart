import 'package:faria2/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('theme applies the selected font family', () {
    final theme = buildFaria2Theme(
      Brightness.light,
      fontFamily: 'Faria2TestFont',
    );
    expect(theme.textTheme.bodyMedium?.fontFamily, 'Faria2TestFont');
    expect(theme.textTheme.titleLarge?.fontFamily, 'Faria2TestFont');
  });
}
