import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lottie/lottie.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final controller = PageController();
  int index = 0;
  bool dontShowAgain = false;

  final pages = const [
    (
      'Bem-vindo',
      'Gerencie senhas com praticidade e segurança.',
      'assets/lottie/intro1.json'
    ),
    (
      'Seguro',
      'Suas senhas ficam associadas à sua conta.',
      'assets/lottie/intro2.json'
    ),
    (
      'Rápido',
      'Gere e salve novas senhas em segundos.',
      'assets/lottie/intro3.json'
    ),
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    // Se marcar "Não mostrar novamente", não exibir Intro da próxima vez
    await prefs.setBool('showIntro', dontShowAgain ? false : true);
    if (!mounted) return;
    // Requisito: ir para Home (o guard de autenticação cuidará do redirecionamento se não logado)
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    final last = index == pages.length - 1;
    return Scaffold(
      appBar: AppBar(title: const Text('Introdução')),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: controller,
              onPageChanged: (i) => setState(() => index = i),
              itemCount: pages.length,
              itemBuilder: (_, i) {
                final (title, subtitle, animPath) = pages[i];
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Lottie.asset(
                        animPath,
                        width: 220,
                        repeat: true,
                      ),
                      const SizedBox(height: 16),
                      Text(title, style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 8),
                      Text(subtitle, textAlign: TextAlign.center),
                      if (last) ...[
                        const SizedBox(height: 24),
                        CheckboxListTile(
                          value: dontShowAgain,
                          onChanged: (v) => setState(() => dontShowAgain = v ?? false),
                          title: const Text('Não mostrar novamente'),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                TextButton(
                  onPressed: index == 0
                      ? null
                      : () => controller.previousPage(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                          ),
                  child: const Text('Voltar'),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: last
                      ? _finish
                      : () => controller.nextPage(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                          ),
                  child: Text(last ? 'Concluir' : 'Avançar'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}