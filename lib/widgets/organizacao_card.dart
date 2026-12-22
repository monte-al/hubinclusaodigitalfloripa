import 'package:flutter/material.dart';

import '../models/organizacao_model.dart';
import '../utils/cnpj_validator.dart';

class OrganizacaoCard extends StatelessWidget {
  final OrganizacaoModel organizacao;

  const OrganizacaoCard({super.key, required this.organizacao});

  void _showDetalhes(BuildContext context) {
    final isOng = organizacao.tipo == 'ONG';
    final end = organizacao.endereco;
    final complemento = (end.complemento != null && end.complemento!.isNotEmpty)
        ? ' - ${end.complemento}'
        : '';

    showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Chip(
                      label: Text(
                        isOng
                            ? 'ONG • Recebe doações'
                            : 'Empresa • Doa hardware',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      backgroundColor: isOng
                          ? const Color(0xFFE0F2FE)
                          : const Color(0xFFDCFCE7),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Fechar detalhes',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  organizacao.nomeFantasia,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (organizacao.razaoSocial.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Razão Social: ${organizacao.razaoSocial}',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: Colors.black54),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  'CNPJ: ${CnpjValidator.format(organizacao.cnpj)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const Divider(height: 24),
                if (organizacao.descricaoCurta != null &&
                    organizacao.descricaoCurta!.isNotEmpty) ...[
                  Text(
                    'Observação',
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(organizacao.descricaoCurta!),
                  const SizedBox(height: 16),
                ],
                Text(
                  isOng
                      ? 'Equipamentos solicitados'
                      : 'Equipamentos disponíveis',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: organizacao.equipamentos
                      .map(
                        (item) => Chip(
                          label: Text(item),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),
                const Divider(height: 24),
                _DetailRow(
                  icon: Icons.location_on_outlined,
                  label:
                      '${end.rua}, ${end.numero}$complemento — ${end.bairro}, ${end.cidade}/${end.estado}',
                ),
                const SizedBox(height: 8),
                _DetailRow(
                  icon: Icons.phone_outlined,
                  label: organizacao.telefone,
                ),
                if (organizacao.links.instagram != null &&
                    organizacao.links.instagram!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _DetailRow(
                    icon: Icons.alternate_email,
                    label: organizacao.links.instagram!,
                  ),
                ],
                if (organizacao.links.site != null &&
                    organizacao.links.site!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _DetailRow(
                    icon: Icons.language,
                    label: organizacao.links.site!,
                  ),
                ],
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Fechar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOng = organizacao.tipo == 'ONG';

    return Semantics(
      button: true,
      label:
          'Ver detalhes de ${organizacao.nomeFantasia}, ${isOng ? "ONG" : "Empresa"}',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _showDetalhes(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        organizacao.nomeFantasia,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Icon(
                      Icons.open_in_new,
                      size: 18,
                      color: Colors.black45,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${organizacao.endereco.bairro} • ${organizacao.endereco.cidade}/${organizacao.endereco.estado}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: organizacao.equipamentos
                      .map(
                        (item) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isOng
                                ? const Color(0xFFE0F2FE)
                                : const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            item,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.phone_outlined,
                      size: 16,
                      color: Colors.black54,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        organizacao.telefone,
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (organizacao.links.instagram != null &&
                        organizacao.links.instagram!.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.alternate_email,
                        size: 16,
                        color: Colors.black54,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          organizacao.links.instagram!,
                          style: Theme.of(context).textTheme.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Toque para ver endereço completo e mais detalhes',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: Theme.of(context).colorScheme.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.black54),
        const SizedBox(width: 8),
        Expanded(child: Text(label)),
      ],
    );
  }
}
