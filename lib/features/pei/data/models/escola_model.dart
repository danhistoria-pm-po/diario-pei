import '../../domain/entities/escola.dart';

class EscolaModel extends Escola {
  const EscolaModel({
    required super.id,
    required super.nome,
    required super.codigoConvite,
    required super.papelUsuario,
    super.plano = 'trial',
    super.licencaValidaAte,
    super.ativo = true,
  });

  static DateTime? _parseDate(Object? value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  factory EscolaModel.fromMap(Map<String, dynamic> map) {
    final escolaNested = map['escolas'];
    if (escolaNested is Map) {
      final escolaMap = Map<String, dynamic>.from(escolaNested);
      return EscolaModel(
        id: escolaMap['id'] as String,
        nome: escolaMap['nome'] as String,
        codigoConvite: escolaMap['codigo_convite'] as String,
        papelUsuario: (map['papel'] as String?) ?? 'professor',
        plano: (escolaMap['plano'] as String?) ?? 'trial',
        licencaValidaAte: _parseDate(escolaMap['licenca_valida_ate']),
        ativo: (escolaMap['ativo'] as bool?) ?? true,
      );
    }

    return EscolaModel(
      id: map['id'] as String,
      nome: map['nome'] as String,
      codigoConvite: map['codigo_convite'] as String,
      papelUsuario:
          (map['papel_usuario'] as String?) ??
          (map['papel'] as String?) ??
          'professor',
      plano: (map['plano'] as String?) ?? 'trial',
      licencaValidaAte: _parseDate(map['licenca_valida_ate']),
      ativo: (map['ativo'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'nome': nome,
      'codigo_convite': codigoConvite,
      'papel_usuario': papelUsuario,
      'plano': plano,
      'licenca_valida_ate': licencaValidaAte?.toIso8601String(),
      'ativo': ativo,
    };
  }
}
