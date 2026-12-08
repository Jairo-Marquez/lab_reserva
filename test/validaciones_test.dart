import 'package:flutter_test/flutter_test.dart';
import 'package:lab_reserva/core/validaciones.dart';

void main() {
  group('Código de inventario', () {
    test('acepta el formato ABC-123', () {
      expect(validarCodigoEquipo('ELE-005'), isNull);
      expect(validarCodigoEquipo(' SIS-010 '), isNull);
    });

    test('rechaza códigos vacíos o mal escritos', () {
      expect(validarCodigoEquipo(''), 'Campo obligatorio.');
      expect(validarCodigoEquipo('ele5'), isNotNull);
      expect(validarCodigoEquipo('ELE-05'), isNotNull);
    });
  });

  group('Fechas de préstamo', () {
    final hoy = DateTime(2026, 12, 7, 15, 30);

    test('acepta un préstamo de hoy a dentro de tres días', () {
      expect(
        validarFechasPrestamo(
          DateTime(2026, 12, 7),
          DateTime(2026, 12, 10),
          hoy: hoy,
        ),
        isNull,
      );
    });

    test('exige ambas fechas', () {
      expect(
        validarFechasPrestamo(null, null, hoy: hoy),
        'Selecciona la fecha de inicio.',
      );
      expect(
        validarFechasPrestamo(DateTime(2026, 12, 8), null, hoy: hoy),
        'Selecciona la fecha de devolución.',
      );
    });

    test('rechaza fechas pasadas, invertidas o de más de 30 días', () {
      expect(
        validarFechasPrestamo(
          DateTime(2026, 12, 6),
          DateTime(2026, 12, 8),
          hoy: hoy,
        ),
        'El préstamo no puede empezar en el pasado.',
      );
      expect(
        validarFechasPrestamo(
          DateTime(2026, 12, 10),
          DateTime(2026, 12, 9),
          hoy: hoy,
        ),
        'La devolución debe ser el mismo día del inicio o posterior.',
      );
      expect(
        validarFechasPrestamo(
          DateTime(2026, 12, 8),
          DateTime(2027, 1, 20),
          hoy: hoy,
        ),
        'Un préstamo dura como máximo 30 días.',
      );
    });
  });
}
