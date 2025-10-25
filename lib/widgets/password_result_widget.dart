import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PasswordResultWidget extends StatelessWidget {
  final String password;
  const PasswordResultWidget({super.key, required this.password});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: const Text('Senha gerada'),
        subtitle: SelectableText(
          password,
          style: const TextStyle(fontFamily: 'monospace'),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.copy),
          tooltip: 'Copiar',
          onPressed: () {
            Clipboard.setData(ClipboardData(text: password));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Senha copiada')),
            );
          },
        ),
      ),
    );
  }
}