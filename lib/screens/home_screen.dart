import 'package:flutter/material.dart';

import 'cadastro_screen.dart';
import 'mural_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollController = ScrollController();
  final _inicioKey = GlobalKey();
  final _muralKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToSection(GlobalKey key) {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCadastroModal(context),
        icon: const Icon(Icons.add),
        label: const Text('Cadastrar'),
        tooltip: 'Abrir formulário de cadastro',
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Topo com logo, título, subtítulo e atalhos
            Container(
              color: colorScheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Row(
                    children: [
                      ClipOval(
                        child: Container(
                          width: 88,
                          height: 88,
                          color: Colors.white,
                          padding: const EdgeInsets.all(2),
                          child: Image.asset(
                            'assets/images/logo.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.devices_other,
                                size: 42,
                                color: colorScheme.primary,
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hub Inclusão Digital Floripa',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Tecnologia, Economia Circular e Inclusão Social em Florianópolis',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontWeight: FontWeight.normal,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 2. Barra de seções logo abaixo do topo
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: () => _scrollToSection(_inicioKey),
                          style: TextButton.styleFrom(
                            backgroundColor: const Color(0xFFF1F5F9),
                            foregroundColor: const Color(0xFF0F172A),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.home_outlined, size: 18),
                          label: const Text('Início'),
                        ),
                        TextButton.icon(
                          onPressed: () => _scrollToSection(_muralKey),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF0F172A),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          icon: const Icon(
                            Icons.view_agenda_outlined,
                            size: 18,
                          ),
                          label: const Text('Mural de Doações'),
                        ),
                        FilledButton.icon(
                          onPressed: () => showCadastroModal(context),
                          icon: const Icon(Icons.add_circle_outline, size: 18),
                          label: const Text('Cadastrar Organização'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),

            // 3. Boas-vindas explicando o projeto
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
                  child: Column(
                    key: _inicioKey,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bem-vindo ao Hub de Inclusão Digital',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Este espaço nasceu para ser uma ponte direta entre empresas e ONGs de Florianópolis e região. '
                        'Acreditamos que a tecnologia que perde função em um escritório ainda tem muito potencial para transformar vidas em projetos sociais.\n\n'
                        'Ao conectar quem precisa receber equipamentos com quem deseja doar de forma consciente, fortalecemos a inclusão digital, '
                        'reduzimos o descarte de lixo eletrônico e construímos uma cidade mais sustentável — unindo consumo responsável e parcerias locais '
                        'para reduzir desigualdades.',
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: Colors.black87, height: 1.5),
                      ),
                      const SizedBox(height: 16),
                      const Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(label: Text('Redução das desigualdades')),
                          Chip(label: Text('Cidades sustentáveis')),
                          Chip(label: Text('Consumo responsável')),
                          Chip(label: Text('Parcerias')),
                        ],
                      ),
                      const SizedBox(height: 60),
                      FilledButton.icon(
                        onPressed: () => showCadastroModal(context),
                        icon: const Icon(Icons.add_circle_outline),
                        label: const Text('Cadastrar ONG ou Empresa'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Separador visual entre Boas-vindas e Mural
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFE2E8F0),
                  ),
                ),
              ),
            ),
            // 4. Mural de Doações
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 40, 24, 96),
                  child: Column(
                    key: _muralKey,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mural de Doações',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      const MuralScreen(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
