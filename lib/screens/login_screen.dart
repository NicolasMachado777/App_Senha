import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final formKey = GlobalKey<FormState>();
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> _signin() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
    } on FirebaseAuthException catch (e) {
      _showAuthError(e);
    } catch (_) {
      _showSnackError('Erro inesperado. Tente novamente.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _signup() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
    } on FirebaseAuthException catch (e) {
      _showAuthError(e);
    } catch (_) {
      _showSnackError('Erro inesperado. Tente novamente.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // ----- Apresentação de erros como SnackBar bonito e consistente -----
  void _showSnack(
    String message, {
    Color? background,
    IconData icon = Icons.info_outline,
  }) {
    final theme = Theme.of(context);
    final bg = background ?? theme.colorScheme.primary;
    final fg = theme.colorScheme.onPrimary;

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: bg,
          content: Row(
            children: [
              Icon(icon, color: fg),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(color: fg),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 4),
        ),
      );
  }

  void _showSnackError(String message) {
    _showSnack(
      message,
      background: Colors.red.shade700,
      icon: Icons.error_outline,
    );
  }

  // ----- Mapeamento amigável dos erros do FirebaseAuth -----
  void _showAuthError(FirebaseAuthException e) {
    final msg = switch (e.code) {
      'invalid-email' => 'E-mail inválido.',
      'user-disabled' => 'Usuário desativado.',
      'user-not-found' => 'Usuário não encontrado. Verifique o e-mail.',
      'wrong-password' => 'Senha incorreta.',
      'invalid-credential' => 'Credenciais inválidas. Verifique e tente novamente.',
      'email-already-in-use' => 'E-mail já está em uso.',
      'weak-password' => 'A senha é muito fraca (mín. 6).',
      'too-many-requests' => 'Muitas tentativas. Aguarde e tente novamente.',
      'operation-not-allowed' => 'Operação não permitida para este projeto.',
      'network-request-failed' => 'Falha de rede. Verifique sua conexão.',
      _ => e.message ?? 'Falha na autenticação.',
    };
    _showSnackError(msg);
  }

  @override
  Widget build(BuildContext context) {
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');

    return Scaffold(
      appBar: AppBar(title: const Text('Entrar / Registrar')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              CustomTextField(
                controller: email,
                label: 'E-mail',
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  final t = v?.trim() ?? '';
                  if (t.isEmpty) return 'Informe o e-mail';
                  if (!emailRegex.hasMatch(t)) return 'E-mail inválido';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: password,
                label: 'Senha (mín. 6)',
                obscure: true,
                validator: (v) => (v == null || v.length < 6)
                    ? 'Mínimo 6 caracteres'
                    : null,
              ),
              const SizedBox(height: 24),
              if (loading)
                const CircularProgressIndicator()
              else
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _signin,
                        child: const Text('Entrar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _signup,
                        child: const Text('Registrar'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}