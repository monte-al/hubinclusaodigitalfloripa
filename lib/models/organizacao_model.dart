import 'package:cloud_firestore/cloud_firestore.dart';

class EnderecoModel {
  final String rua;
  final String numero;
  final String? complemento;
  final String bairro;
  final String cidade;
  final String estado;

  const EnderecoModel({
    required this.rua,
    required this.numero,
    this.complemento,
    required this.bairro,
    required this.cidade,
    required this.estado,
  });

  Map<String, dynamic> toMap() {
    return {
      'rua': rua.trim(),
      'numero': numero.trim(),
      if (complemento != null && complemento!.trim().isNotEmpty)
        'complemento': complemento!.trim(),
      'bairro': bairro.trim(),
      'cidade': cidade.trim(),
      'estado': estado.trim().toUpperCase(),
    };
  }

  factory EnderecoModel.fromMap(Map<String, dynamic> map) {
    return EnderecoModel(
      rua: map['rua'] as String? ?? '',
      numero: map['numero'] as String? ?? '',
      complemento: map['complemento'] as String?,
      bairro: map['bairro'] as String? ?? '',
      cidade: map['cidade'] as String? ?? '',
      estado: map['estado'] as String? ?? '',
    );
  }
}

class LinksModel {
  final String? site;
  final String? instagram;

  const LinksModel({this.site, this.instagram});

  Map<String, dynamic> toMap() {
    return {
      if (site != null && site!.trim().isNotEmpty) 'site': site!.trim(),
      if (instagram != null && instagram!.trim().isNotEmpty)
        'instagram': instagram!.trim(),
    };
  }

  factory LinksModel.fromMap(Map<String, dynamic> map) {
    return LinksModel(
      site: map['site'] as String?,
      instagram: map['instagram'] as String?,
    );
  }
}

class OrganizacaoModel {
  /// Valores esperados: 'ONG' ou 'EMPRESA'.
  final String tipo;
  final String razaoSocial;
  final String nomeFantasia;
  final String cnpj; // Apenas 14 dígitos numéricos
  final String telefone;
  final EnderecoModel endereco;
  final LinksModel links;
  final List<String> equipamentos;
  final String? descricaoCurta;
  final DateTime? criadoEm;

  const OrganizacaoModel({
    required this.tipo,
    required this.razaoSocial,
    required this.nomeFantasia,
    required this.cnpj,
    required this.telefone,
    required this.endereco,
    required this.links,
    required this.equipamentos,
    this.descricaoCurta,
    this.criadoEm,
  });

  /// Converte para o formato salvo no Firestore usando serverTimestamp().
  Map<String, dynamic> toFirestore() {
    return {
      'tipo': tipo,
      'razao_social': razaoSocial.trim(),
      'nome_fantasia': nomeFantasia.trim(),
      'cnpj': cnpj,
      'telefone': telefone.trim(),
      'endereco': endereco.toMap(),
      'links': links.toMap(),
      'equipamentos': equipamentos,
      if (descricaoCurta != null && descricaoCurta!.trim().isNotEmpty)
        'descricao_curta': descricaoCurta!.trim(),
      'criado_em': FieldValue.serverTimestamp(),
    };
  }

  factory OrganizacaoModel.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final timestamp = data['criado_em'];

    return OrganizacaoModel(
      tipo: data['tipo'] as String? ?? 'ONG',
      razaoSocial: data['razao_social'] as String? ?? '',
      nomeFantasia: data['nome_fantasia'] as String? ?? '',
      cnpj: data['cnpj'] as String? ?? doc.id,
      telefone: data['telefone'] as String? ?? '',
      endereco: EnderecoModel.fromMap(
        Map<String, dynamic>.from(data['endereco'] as Map? ?? {}),
      ),
      links: LinksModel.fromMap(
        Map<String, dynamic>.from(data['links'] as Map? ?? {}),
      ),
      equipamentos: List<String>.from(data['equipamentos'] as List? ?? []),
      descricaoCurta: data['descricao_curta'] as String?,
      criadoEm: timestamp is Timestamp ? timestamp.toDate() : null,
    );
  }
}
