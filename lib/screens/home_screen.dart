import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final query = FirebaseFirestore.instance
        .collection('passwords')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: Text(user.email ?? 'Minha conta'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
              }
            },
            tooltip: 'Sair',
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: query,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Não foi possível carregar as senhas.'),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => (context as Element).markNeedsBuild(),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            );
          }

          final docs = snapshot.data?.docs ?? [];
          final hasItems = docs.isNotEmpty;

          // ✅ Sempre renderiza a lista com o banner no topo
          return ListView.builder(
            itemCount: hasItems ? (docs.length + 1) : 2,
            // se vazio: 2 itens => [banner, mensagem vazia]
            itemBuilder: (_, i) {
              // i == 0: Banner premium SEMPRE
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/premium_banner.png',
                      height: 200,             // ajuste a altura aqui
                      width: double.infinity,  // ocupa a largura
                      fit: BoxFit.cover,       // cover para um corte elegante
                    ),
                  ),
                );
              }

              // Estado vazio: após o banner, mostra mensagem amigável
              if (!hasItems && i == 1) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('Nenhuma senha salva'),
                      subtitle: const Text('Toque no botão + para criar sua primeira senha.'),
                    ),
                  ),
                );
              }

              // Itens reais da coleção (compensando o offset do banner)
              final doc = docs[i - 1];
              final data = doc.data() as Map<String, dynamic>;
              final label = data['label'] as String? ?? '(Sem rótulo)';
              final password = data['password'] as String? ?? '';

              return _PasswordTile(
                label: label,
                password: password,
                onDelete: () => doc.reference.delete(),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/new-password'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _PasswordTile extends StatefulWidget {
  final String label;
  final String password;
  final VoidCallback onDelete;

  const _PasswordTile({
    required this.label,
    required this.password,
    required this.onDelete,
  });

  @override
  State<_PasswordTile> createState() => _PasswordTileState();
}

class _PasswordTileState extends State<_PasswordTile> {
  bool visible = false;

  @override
  Widget build(BuildContext context) {
    final baseLen = widget.password.isNotEmpty ? widget.password.length : 8;
    final maskLen = baseLen < 4 ? 4 : (baseLen > 16 ? 16 : baseLen);
    final masked = '•' * maskLen;

    return ListTile(
      title: Text(widget.label),
      subtitle: Text(visible ? widget.password : masked),
      leading: IconButton(
        icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
        onPressed: () => setState(() => visible = !visible),
        tooltip: visible ? 'Ocultar' : 'Exibir',
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete),
        onPressed: widget.onDelete,
        tooltip: 'Excluir',
      ),
      onTap: () {
        Clipboard.setData(ClipboardData(text: widget.password));
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Senha copiada')));
      },
    );
  }
}