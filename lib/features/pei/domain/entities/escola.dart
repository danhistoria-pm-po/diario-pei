class Escola {
  const Escola({
    required this.id,
    required this.nome,
    required this.codigoConvite,
    required this.papelUsuario,
    this.plano = 'trial',
    this.licencaValidaAte,
    this.ativo = true,
  });

  final String id;
  final String nome;
  final String codigoConvite;
  final String papelUsuario;
  final String plano;
  final DateTime? licencaValidaAte;
  final bool ativo;

  bool get isTrial => plano.toLowerCase() == 'trial';

  bool get isLicencaValida =>
      ativo &&
      (licencaValidaAte == null || DateTime.now().isBefore(licencaValidaAte!));

  int get diasRestantesLicenca {
    if (licencaValidaAte == null) return 0;
    final diferenca = licencaValidaAte!.difference(DateTime.now()).inDays;
    return diferenca < 0 ? 0 : diferenca;
  }

  Escola copyWith({
    String? id,
    String? nome,
    String? codigoConvite,
    String? papelUsuario,
    String? plano,
    DateTime? licencaValidaAte,
    bool? ativo,
  }) {
    return Escola(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      codigoConvite: codigoConvite ?? this.codigoConvite,
      papelUsuario: papelUsuario ?? this.papelUsuario,
      plano: plano ?? this.plano,
      licencaValidaAte: licencaValidaAte ?? this.licencaValidaAte,
      ativo: ativo ?? this.ativo,
    );
  }
}
