import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Convierte un error de Supabase o de red en un mensaje para el usuario.
String mensajeDeError(Object error) {
  if (error is AuthException) {
    switch (error.code) {
      case 'invalid_credentials':
        return 'Correo o contraseña incorrectos.';
      case 'user_already_exists':
      case 'email_exists':
        return 'Ya existe una cuenta con ese correo.';
      case 'weak_password':
        return 'La contraseña es muy débil: usa al menos 6 caracteres.';
      case 'email_address_invalid':
        return 'El correo no es válido.';
      case 'over_request_rate_limit':
      case 'over_email_send_rate_limit':
        return 'Demasiados intentos. Espera un momento y vuelve a probar.';
    }
    return error.message;
  }
  if (error is PostgrestException) {
    if (error.code == '23505') return 'Ya existe un equipo con ese código.';
    if (error.code == '23503') {
      return 'El equipo tiene préstamos registrados; márcalo como «De baja».';
    }
    if (error.code == '23P01') {
      return 'El equipo ya está prestado en esas fechas.';
    }
    if (error.code == '23514') {
      return 'Algún dato no es válido. Revisa el formulario.';
    }
    if (error.code == 'PGRST116') {
      return 'No se encontró el registro o no tienes permiso para cambiarlo.';
    }
    if (error.code == '42501') {
      return 'No tienes permiso para realizar esta acción.';
    }
    return error.message;
  }
  if (error is SocketException ||
      error is TimeoutException ||
      error is AuthRetryableFetchException) {
    return 'Sin conexión con el servidor. Revisa tu Internet.';
  }
  return 'Ocurrió un error inesperado.';
}
