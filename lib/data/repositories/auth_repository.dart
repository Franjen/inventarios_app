import '../models/models.dart';

/// Contrato de autenticación independiente del transporte HTTP.
abstract interface class AuthRepository {
  Future<SesionAutenticada> iniciar({
    required String email,
    required String password,
  });
  Future<Usuario> registrar({
    required String nombre,
    required String email,
    required String password,
  });
  Future<Usuario> perfil();
}
