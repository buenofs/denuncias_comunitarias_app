/// Enum que representa o status de uma denúncia no sistema.
enum ReportStatus {
  pending,
  underReview,
  inProgress,
  resolved,
  rejected;

  /// Retorna um rótulo amigável em português para exibição na interface.
  String get label {
    switch (this) {
      case ReportStatus.pending:
        return 'Pendente';
      case ReportStatus.underReview:
        return 'Em Análise';
      case ReportStatus.inProgress:
        return 'Em Andamento';
      case ReportStatus.resolved:
        return 'Resolvido';
      case ReportStatus.rejected:
        return 'Rejeitado';
    }
  }
}

