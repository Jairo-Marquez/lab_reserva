/// Validaciones de formularios. Devuelven el mensaje de error o null.
/// Están aparte de las vistas para poder probarlas sin la interfaz.
library;

final _patronCorreo = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
final _patronCodigo = RegExp(r'^[A-Z]{2,5}-\d{3}$');

String? validarObligatorio(
  String? valor, [
  String mensaje = 'Campo obligatorio.',
]) => (valor == null || valor.trim().isEmpty) ? mensaje : null;

String? validarNombre(String? valor) =>
    validarObligatorio(valor, 'Escribe tu nombre.');

String? validarCorreo(String? valor) {
  final correo = valor?.trim() ?? '';
  if (correo.isEmpty) return 'Escribe tu correo.';
  if (!_patronCorreo.hasMatch(correo)) return 'El correo no es válido.';
  return null;
}

String? validarContrasena(String? valor, {required bool esRegistro}) {
  if (valor == null || valor.isEmpty) return 'Escribe tu contraseña.';
  if (esRegistro && valor.length < 6) return 'Usa al menos 6 caracteres.';
  return null;
}

/// Código de inventario: prefijo en mayúsculas, guion y tres dígitos (ELE-005).
String? validarCodigoEquipo(String? valor) {
  final codigo = valor?.trim() ?? '';
  if (codigo.isEmpty) return 'Campo obligatorio.';
  if (!_patronCodigo.hasMatch(codigo)) {
    return 'Usa el formato ABC-123 (por ejemplo ELE-005).';
  }
  return null;
}

/// Fechas de un préstamo: ambas elegidas, inicio desde hoy y devolución
/// el mismo día o después, con un máximo de 30 días.
String? validarFechasPrestamo(
  DateTime? inicio,
  DateTime? devolucion, {
  required DateTime hoy,
}) {
  if (inicio == null) return 'Selecciona la fecha de inicio.';
  if (devolucion == null) return 'Selecciona la fecha de devolución.';
  final dia = DateTime(hoy.year, hoy.month, hoy.day);
  if (inicio.isBefore(dia)) return 'El préstamo no puede empezar en el pasado.';
  if (devolucion.isBefore(inicio)) {
    return 'La devolución debe ser el mismo día del inicio o posterior.';
  }
  if (devolucion.difference(inicio).inDays > 30) {
    return 'Un préstamo dura como máximo 30 días.';
  }
  return null;
}
