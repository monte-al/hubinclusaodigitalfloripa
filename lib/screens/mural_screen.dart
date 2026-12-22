import 'package:flutter/material.dart';

import '../models/organizacao_model.dart';
import '../services/organizacao_service.dart';
import '../widgets/organizacao_card.dart';

class MuralScreen extends StatelessWidget {
  const MuralScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = OrganizacaoService();

    return StreamBuilder<List<OrganizacaoModel>>(
      stream: service.watchOrganizacoes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Não foi possível carregar o mural agora. Tente novamente em instantes.',
              style: TextStyle(color: Color(0xFF991B1B)),
            ),
          );
        }

        final todas = snapshot.data ?? [];
        final ongs = todas.where((org) => org.tipo == 'ONG').toList();
        final empresas = todas.where((org) => org.tipo == 'EMPRESA').toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 900;

            final ongsSection = _MuralColumn(
              title: 'ONGs precisando de equipamentos',
              subtitle:
                  'Instituições que recebem doações para inclusão digital.',
              accentColor: const Color(0xFF0369A1),
              emptyMessage: 'Nenhuma ONG cadastrada ainda.',
              items: ongs,
            );

            final empresasSection = _MuralColumn(
              title: 'Empresas doadoras',
              subtitle: 'Organizações com hardware disponível para doação.',
              accentColor: const Color(0xFF15803D),
              emptyMessage: 'Nenhuma empresa cadastrada ainda.',
              items: empresas,
            );

            if (isDesktop) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: ongsSection),
                  const SizedBox(width: 24),
                  Expanded(child: empresasSection),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ongsSection,
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Divider(thickness: 1.5),
                ),
                empresasSection,
              ],
            );
          },
        );
      },
    );
  }
}

class _MuralColumn extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color accentColor;
  final String emptyMessage;
  final List<OrganizacaoModel> items;

  const _MuralColumn({
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.emptyMessage,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 6,
              height: 28,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Colors.black54),
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black12),
            ),
            child: Text(
              emptyMessage,
              style: const TextStyle(color: Colors.black54),
            ),
          )
        else
          ...items.map(
            (org) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OrganizacaoCard(organizacao: org),
            ),
          ),
      ],
    );
  }
}
