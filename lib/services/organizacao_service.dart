import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/organizacao_model.dart';
import '../utils/cnpj_validator.dart';

class OrganizacaoException implements Exception {
  final String message;
  const OrganizacaoException(this.message);

  @override
  String toString() => message;
}

class OrganizacaoService {
  OrganizacaoService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  static const String _collectionName = 'organizacoes';

  CollectionReference get _collection => _firestore.collection(_collectionName);

  /// Stream em tempo real ordenado pelos cadastros mais recentes.
  Stream<List<OrganizacaoModel>> watchOrganizacoes() {
    return _collection
        .orderBy('criado_em', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => OrganizacaoModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Cadastra uma organização usando o CNPJ limpo como ID único do documento.
  Future<void> cadastrarOrganizacao(OrganizacaoModel organizacao) async {
    final cnpjLimpo = CnpjValidator.clean(organizacao.cnpj);

    if (!CnpjValidator.isValid(cnpjLimpo)) {
      throw const OrganizacaoException(
        'CNPJ inválido. Verifique os dígitos informados.',
      );
    }

    try {
      final docRef = _collection.doc(cnpjLimpo);
      final existing = await docRef.get();

      if (existing.exists) {
        throw const OrganizacaoException(
          'Este CNPJ já está cadastrado no mural.',
        );
      }

      await docRef.set(
        OrganizacaoModel(
          tipo: organizacao.tipo,
          razaoSocial: organizacao.razaoSocial,
          nomeFantasia: organizacao.nomeFantasia,
          cnpj: cnpjLimpo,
          telefone: organizacao.telefone,
          endereco: organizacao.endereco,
          links: organizacao.links,
          equipamentos: organizacao.equipamentos,
          descricaoCurta: organizacao.descricaoCurta,
        ).toFirestore(),
      );
    } on OrganizacaoException {
      rethrow;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw const OrganizacaoException(
          'Não foi possível concluir o cadastro. Verifique se o CNPJ já existe.',
        );
      }
      throw OrganizacaoException(
        'Erro ao salvar no banco de dados (${e.code}).',
      );
    } catch (_) {
      throw const OrganizacaoException(
        'Ocorreu um erro inesperado ao realizar o cadastro. Tente novamente.',
      );
    }
  }
}
