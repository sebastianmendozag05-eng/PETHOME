import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'auth_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _apellido = TextEditingController();
  final _edad = TextEditingController();
  final _telefono = TextEditingController();
  final _direccion = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmar = TextEditingController();
  String? _genero;
  bool _isLogin = true;
  bool _ocultar = true;

  @override
  void dispose() {
    _nombre.dispose();
    _apellido.dispose();
    _edad.dispose();
    _telefono.dispose();
    _direccion.dispose();
    _email.dispose();
    _password.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  String? _validarNombre(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Escribe tu nombre';
    if (t.length < 2) return 'Escribe un nombre válido';
    return null;
  }

  String? _validarApellido(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Escribe tu apellido paterno';
    if (t.length < 2) return 'Escribe un apellido válido';
    return null;
  }

  String? _validarEdad(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Escribe tu edad';
    final edad = int.tryParse(t);
    if (edad == null) return 'Escribe solo números';
    if (edad < 18) return 'Debes ser mayor de edad para adoptar';
    if (edad > 100) return 'Escribe una edad válida';
    return null;
  }

  String? _validarTelefono(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Escribe tu teléfono';
    if (!RegExp(r'^\d{10}$').hasMatch(t)) return 'Debe tener 10 dígitos';
    return null;
  }

  String? _validarDireccion(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Escribe tu dirección';
    if (t.length < 8) return 'Escribe calle, número y colonia';
    return null;
  }

  Widget _campoPerfil({
    required TextEditingController controller,
    required String label,
    required IconData icono,
    required String? Function(String?) validator,
    required bool loading,
    TextInputType tipo = TextInputType.text,
    TextCapitalization mayusculas = TextCapitalization.none,
    List<TextInputFormatter>? formatos,
    List<String>? hints,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        enabled: !loading,
        keyboardType: tipo,
        textCapitalization: mayusculas,
        inputFormatters: formatos,
        textInputAction: TextInputAction.next,
        autofillHints: hints,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icono),
        ),
        validator: validator,
      ),
    );
  }

  String? _validarCorreo(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Escribe tu correo';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
      return 'Escribe un correo válido';
    }
    return null;
  }

  String? _validarPassword(String? v) {
    if (v == null || v.isEmpty) return 'Escribe tu contraseña';
    if (v.length < 6) return 'Mínimo 6 caracteres';
    return null;
  }

  String? _validarConfirmacion(String? v) {
    if (v == null || v.isEmpty) return 'Confirma tu contraseña';
    if (v != _password.text) return 'Las contraseñas no coinciden';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final correo = _email.text.trim();
    final ok = _isLogin
        ? await auth.login(correo, _password.text)
        : await auth.register(correo, _password.text, {
            'nombre': _nombre.text.trim(),
            'apellidoPaterno': _apellido.text.trim(),
            'edad': int.parse(_edad.text.trim()),
            'genero': _genero,
            'telefono': _telefono.text.trim(),
            'direccion': _direccion.text.trim(),
          });
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(auth.error ?? 'Error')));
    }
  }

  void _cambiarModo() {
    setState(() {
      _isLogin = !_isLogin;
      _confirmar.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthProvider>().isLoading;
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.primaryContainer, c.surface],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: c.surface,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: c.primary.withValues(alpha: 0.25),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/logo.jpg',
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              Icon(Icons.pets, size: 56, color: c.primary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'PETHOME',
                      style: t.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3,
                        color: c.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Adopta, no abandones',
                      style: t.titleSmall?.copyWith(color: c.onSurfaceVariant),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                _isLogin ? 'Iniciar sesión' : 'Crear cuenta',
                                style: t.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isLogin
                                    ? 'Entra para ver y publicar mascotas'
                                    : 'Regístrate para adoptar o publicar',
                                style: t.bodyMedium,
                              ),
                              const SizedBox(height: 20),
                              if (!_isLogin) ...[
                                _campoPerfil(
                                  controller: _nombre,
                                  label: 'Nombre(s)',
                                  icono: Icons.person_outline,
                                  validator: _validarNombre,
                                  loading: loading,
                                  mayusculas: TextCapitalization.words,
                                  hints: const [AutofillHints.givenName],
                                ),
                                _campoPerfil(
                                  controller: _apellido,
                                  label: 'Apellido paterno',
                                  icono: Icons.badge_outlined,
                                  validator: _validarApellido,
                                  loading: loading,
                                  mayusculas: TextCapitalization.words,
                                  hints: const [AutofillHints.familyName],
                                ),
                                _campoPerfil(
                                  controller: _edad,
                                  label: 'Edad',
                                  icono: Icons.cake_outlined,
                                  validator: _validarEdad,
                                  loading: loading,
                                  tipo: TextInputType.number,
                                  formatos: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(3),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _genero,
                                    isExpanded: true,
                                    decoration: const InputDecoration(
                                      labelText: 'Género',
                                      prefixIcon: Icon(Icons.wc_outlined),
                                    ),
                                    items: const [
                                      'Mujer',
                                      'Hombre',
                                      'Prefiero no decirlo',
                                    ]
                                        .map(
                                          (o) => DropdownMenuItem(
                                            value: o,
                                            child: Text(o),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: loading
                                        ? null
                                        : (v) => setState(() => _genero = v),
                                    validator: (v) =>
                                        v == null ? 'Selecciona una opción' : null,
                                  ),
                                ),
                                _campoPerfil(
                                  controller: _telefono,
                                  label: 'Teléfono (10 dígitos)',
                                  icono: Icons.phone_outlined,
                                  validator: _validarTelefono,
                                  loading: loading,
                                  tipo: TextInputType.phone,
                                  formatos: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(10),
                                  ],
                                  hints: const [AutofillHints.telephoneNumber],
                                ),
                                _campoPerfil(
                                  controller: _direccion,
                                  label: 'Dirección',
                                  icono: Icons.home_outlined,
                                  validator: _validarDireccion,
                                  loading: loading,
                                  mayusculas: TextCapitalization.sentences,
                                  hints: const [AutofillHints.fullStreetAddress],
                                ),
                              ],
                              TextFormField(
                                controller: _email,
                                enabled: !loading,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                decoration: const InputDecoration(
                                  labelText: 'Correo electrónico',
                                  prefixIcon: Icon(Icons.email_outlined),
                                ),
                                validator: _validarCorreo,
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _password,
                                enabled: !loading,
                                obscureText: _ocultar,
                                textInputAction: _isLogin
                                    ? TextInputAction.done
                                    : TextInputAction.next,
                                autofillHints: [
                                  _isLogin
                                      ? AutofillHints.password
                                      : AutofillHints.newPassword,
                                ],
                                decoration: InputDecoration(
                                  labelText: 'Contraseña',
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    tooltip: _ocultar
                                        ? 'Mostrar contraseña'
                                        : 'Ocultar contraseña',
                                    icon: Icon(
                                      _ocultar
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                    onPressed: () =>
                                        setState(() => _ocultar = !_ocultar),
                                  ),
                                ),
                                validator: _validarPassword,
                                onFieldSubmitted: (_) {
                                  if (_isLogin && !loading) _submit();
                                },
                              ),
                              if (!_isLogin) ...[
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _confirmar,
                                  enabled: !loading,
                                  obscureText: _ocultar,
                                  textInputAction: TextInputAction.done,
                                  decoration: const InputDecoration(
                                    labelText: 'Confirmar contraseña',
                                    prefixIcon: Icon(Icons.lock_outline),
                                  ),
                                  validator: _validarConfirmacion,
                                  onFieldSubmitted: (_) {
                                    if (!loading) _submit();
                                  },
                                ),
                              ],
                              const SizedBox(height: 24),
                              FilledButton(
                                onPressed: loading ? null : _submit,
                                child: loading
                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : Text(
                                        _isLogin ? 'Entrar' : 'Registrarme',
                                      ),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: loading ? null : _cambiarModo,
                                child: Text(
                                  _isLogin
                                      ? '¿No tienes cuenta? Regístrate'
                                      : '¿Ya tienes cuenta? Inicia sesión',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
