import 'package:flutter_test/flutter_test.dart';
import 'package:unit_converter/converter.dart';

void main() {
  group('відстань', () {
    const c = Converter(distance);

    test('км у метри', () {
      expect(c.convert(2.5, distance.units[1], distance.units[0]), 2500);
    });

    test('милі у км', () {
      final r = c.convert(1, distance.units[2], distance.units[1]);
      expect(r, closeTo(1.609344, 1e-9));
    });
  });

  group('температура', () {
    const c = Converter(temperature);
    final celsius = temperature.units[0];
    final fahrenheit = temperature.units[1];
    final kelvin = temperature.units[2];

    test('100 C це 212 F', () {
      expect(c.convert(100, celsius, fahrenheit), closeTo(212, 1e-9));
    });

    test('0 K це -273.15 C', () {
      expect(c.convert(0, kelvin, celsius), closeTo(-273.15, 1e-9));
    });

    test('нижче абсолютного нуля - помилка', () {
      expect(() => c.convert(-300, celsius, kelvin),
          throwsA(isA<ConverterException>()));
    });
  });

  group('введення', () {
    test('кома як роздільник', () {
      expect(Converter.parse('3,5'), 3.5);
    });

    test('порожній рядок', () {
      expect(() => Converter.parse('  '), throwsA(isA<ConverterException>()));
    });

    test('літери', () {
      expect(() => Converter.parse('abc'), throwsA(isA<ConverterException>()));
    });

    test('форматування без зайвих нулів', () {
      expect(Converter.format(2500.0), '2500');
      expect(Converter.format(0.1 + 0.2), '0.3');
    });
  });
}
