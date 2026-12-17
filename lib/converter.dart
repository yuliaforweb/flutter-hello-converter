// Логіка конвертації. Нічого про віджети тут не знає, тому легко тестується.

class ConverterException implements Exception {
  ConverterException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Одиниця виміру. До базової одиниці категорії переходимо так:
/// base = value * scale + offset (offset потрібен тільки для температури).
class Unit {
  const Unit(this.name, this.scale, [this.offset = 0]);

  final String name;
  final double scale;
  final double offset;

  double toBase(double value) => value * scale + offset;
  double fromBase(double base) => (base - offset) / scale;
}

class UnitCategory {
  const UnitCategory(this.name, this.units, {this.minBase});

  final String name;
  final List<Unit> units;

  /// Нижня межа в базових одиницях (для температури - абсолютний нуль).
  final double? minBase;
}

const distance = UnitCategory('Відстань', [
  Unit('метри', 1),
  Unit('кілометри', 1000),
  Unit('милі', 1609.344),
  Unit('фути', 0.3048),
]);

const temperature = UnitCategory(
  'Температура',
  [
    Unit('°C', 1),
    Unit('°F', 5 / 9, -160 / 9),
    Unit('K', 1, -273.15),
  ],
  minBase: -273.15,
);

const mass = UnitCategory('Маса', [
  Unit('кілограми', 1),
  Unit('грами', 0.001),
  Unit('фунти', 0.45359237),
]);

const allCategories = [distance, temperature, mass];

class Converter {
  const Converter(this.category);

  final UnitCategory category;

  /// Розбирає текст із поля. Кому приймаємо нарівні з крапкою.
  static double parse(String raw) {
    final text = raw.trim().replaceAll(',', '.');
    if (text.isEmpty) {
      throw ConverterException('Введіть число');
    }
    final value = double.tryParse(text);
    if (value == null || value.isNaN || value.isInfinite) {
      throw ConverterException('«$raw» - це не число');
    }
    return value;
  }

  double convert(double value, Unit from, Unit to) {
    final base = from.toBase(value);
    final min = category.minBase;
    if (min != null && base < min - 1e-9) {
      throw ConverterException('Нижче абсолютного нуля бути не може');
    }
    return to.fromBase(base);
  }

  /// Те саме, але з рядка. Результат трохи округлюємо для показу.
  String convertText(String raw, Unit from, Unit to) {
    final result = convert(parse(raw), from, to);
    return format(result);
  }

  static String format(double v) {
    final rounded = double.parse(v.toStringAsPrecision(10));
    var s = rounded.toString();
    if (s.endsWith('.0')) s = s.substring(0, s.length - 2);
    return s;
  }
}
