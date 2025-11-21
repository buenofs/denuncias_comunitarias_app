/// Enum que representa os tipos de problemas urbanos que podem ser denunciados.
enum ReportCategory {
  buracoNaVia,
  iluminacaoPublica,
  lixoOuEntulho,
  esgotoOuDrenagem,
  vandalismo,
  outros;

  /// Retorna um rótulo amigável em português para exibição na interface.
  String get label {
    switch (this) {
      case ReportCategory.buracoNaVia:
        return 'Buraco na Via';
      case ReportCategory.iluminacaoPublica:
        return 'Iluminação Pública';
      case ReportCategory.lixoOuEntulho:
        return 'Lixo ou Entulho';
      case ReportCategory.esgotoOuDrenagem:
        return 'Esgoto ou Drenagem';
      case ReportCategory.vandalismo:
        return 'Vandalismo';
      case ReportCategory.outros:
        return 'Outros';
    }
  }
}

