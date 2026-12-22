import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocktaking_app/ui/features/converter/widgets/conversion_card.dart';

void main() {
  TextEditingValue format(
    NumericInputFormatter formatter, {
    required String oldText,
    required String newText,
    int? cursorOffset,
  }) {
    final int offset = cursorOffset ?? newText.length;
    return formatter.formatEditUpdate(
      TextEditingValue(
        text: oldText,
        selection: TextSelection.collapsed(offset: oldText.length),
      ),
      TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: offset),
      ),
    );
  }

  group('NumericInputFormatter', () {
    test('normalizes decimal comma and trims pasted whitespace accurately', () {
      const NumericInputFormatter formatter = NumericInputFormatter(
        allowNegative: true,
      );

      final TextEditingValue commaResult = format(
        formatter,
        oldText: '37',
        newText: '37,5',
      );
      expect(commaResult.text, '37.5');
      expect(commaResult.selection.baseOffset, 4);

      final TextEditingValue pastedResult = format(
        formatter,
        oldText: '',
        newText: '  -12,5  ',
        cursorOffset: 7,
      );
      expect(pastedResult.text, '-12.5');
      expect(pastedResult.selection.baseOffset, 5);
    });

    test('rejects multiple dots, scientific notation, and invalid noise', () {
      const NumericInputFormatter formatter = NumericInputFormatter(
        allowNegative: true,
      );

      expect(
        format(formatter, oldText: '12.3', newText: '12.3.4').text,
        '12.3',
      );
      expect(format(formatter, oldText: '12', newText: '12e3').text, '12');
      expect(format(formatter, oldText: '12', newText: '12 3').text, '12');
      expect(format(formatter, oldText: '12', newText: '12-3').text, '12');
    });

    test('blocks negative sign when allowNegative is false', () {
      const NumericInputFormatter unsignedFormatter = NumericInputFormatter(
        allowNegative: false,
      );

      expect(
        format(unsignedFormatter, oldText: '', newText: '-').text,
        isEmpty,
      );
      expect(
        format(unsignedFormatter, oldText: '10', newText: '-10').text,
        '10',
      );
      expect(
        format(unsignedFormatter, oldText: '', newText: '0,25').text,
        '0.25',
      );
    });
  });
}
