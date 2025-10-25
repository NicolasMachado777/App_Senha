import 'dart:convert';
import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/password_result_widget.dart';

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key});

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  static const String API_BASE_URL =
      'https://safekey-api-a1bd9aa97953.herokuapp.com';

  double length = 12;
  bool includeLowercase = true;
  bool includeNumbers = true;
  bool includeSymbols = true;
  bool includeUppercase = true;
  bool loading = false;
  String? generated;

  Future<void> _generate() async {
    setState(() => loading = true);
    try {
      final uri = Uri.parse('$API_BASE_URL/generate');

      final body = {
        "length": length.toInt(),
        "includeLowercase": includeLowercase,
        "includeUppercase": includeUppercase,
        "includeNumbers": includeNumbers,
        "includeSymbols": includeSymbols,
      };

      dev.log('➡️ POST $uri', name: 'PasswordAPI');
      dev.log('payload=$body', name: 'PasswordAPI');

      final resp = await http
          .post(
            uri,
            headers: {"Content-Type": "application/json"},
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 12));

      dev.log('⬅️ Status: ${resp.statusCode}', name: 'PasswordAPI');

      if (resp.statusCode == 200) {
        final data = json.decode(resp.body) as Map<String, dynamic>;
        final pwd = data['password'] as String?;
        if (pwd == null || pwd.isEmpty) {
          throw Exception('Resposta sem campo "password"');
        }
        setState(() => generated = pwd);
        return;
      }
      final errText = resp.body.isNotEmpty
          ? resp.body
          : 'HTTP ${resp.statusCode}';
      throw Exception(errText);
    } catch (e, st) {
      dev.log(
        '❌ Erro ao gerar senha via API: $e',
        name: 'PasswordAPI',
        stackTrace: st,
      );

      
if (!mounted) return;
      _showSnack('Não foi possível gerar a senha. Tente novamente.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _save() async {
    if (generated == null || generated!.isEmpty) {
      _showSnack('Gere uma senha primeiro');
      return;
    }

    final formKey = GlobalKey<FormState>();
    final labelCtrl = TextEditingController();

    final label = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Salvar senha'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: labelCtrl,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Rótulo (ex.: E-mail pessoal, Banco, ...)',
              border: OutlineInputBorder(),
            ),
            validator: (v) {
              final t = v?.trim() ?? '';
              if (t.isEmpty) return 'Informe um rótulo';
              if (t.length < 3) return 'Mínimo 3 caracteres';
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(ctx, labelCtrl.text.trim());
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (label == null || label.isEmpty) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      _showSnack('Sessão expirada. Faça login novamente.');
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('passwords').add({
        'label': label,
        'password': generated, // (Para produção, criptografe antes de salvar)
        'userId': uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseException catch (e) {
      _showSnack(e.message ?? 'Falha ao salvar. Tente novamente.');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final canSave = generated != null && generated!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nova Senha'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'Senha App',
              applicationVersion: '1.0.0',
              children: const [
                Text('Gere senhas fortes e salve no Firestore.'),
              ],
            ),
            tooltip: 'Sobre',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: canSave ? _save : null,
        child: const Icon(Icons.save),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ExpansionTile(
              initiallyExpanded: true,
              title: const Text('Configurações'),
              children: [
                ListTile(
                  title: Text('Tamanho: ${length.toInt()}'),
                  subtitle: Slider(
                    min: 6,
                    max: 64,
                    divisions: 58,
                    value: length,
                    onChanged: (v) => setState(() => length = v),
                  ),
                ),
                SwitchListTile(
                  value: includeLowercase,
                  onChanged: (v) => setState(() => includeLowercase = v),
                  title: const Text('Incluir minúsculas'),
                ),
                SwitchListTile(
                  value: includeNumbers,
                  onChanged: (v) => setState(() => includeNumbers = v),
                  title: const Text('Incluir números'),
                ),
                SwitchListTile(
                  value: includeSymbols,
                  onChanged: (v) => setState(() => includeSymbols = v),
                  title: const Text('Incluir símbolos'),
                ),
                SwitchListTile(
                  value: includeUppercase,
                  onChanged: (v) => setState(() => includeUppercase = v),
                  title: const Text('Incluir maiúsculas'),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: loading ? null : _generate,
                  icon: const Icon(Icons.flash_on),
                  label: const Text('Gerar senha'),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          if (loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: CircularProgressIndicator(),
              ),
            ),
          if (generated != null)
            PasswordResultWidget(password: generated!), // <- widget personalizado
        ],
      ),
    );
  }
}
