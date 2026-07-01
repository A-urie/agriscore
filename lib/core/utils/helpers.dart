String formatMontant(double montant) {
  return '${montant.toStringAsFixed(0)} FCFA';
}

String formatDate(DateTime date) {
  const mois = [
    'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
  ];
  return '${date.day} ${mois[date.month - 1]} ${date.year}';
}

String formatSuperficie(double hectares) {
  if (hectares >= 1) {
    return '${hectares.toStringAsFixed(1)} ha';
  }
  final ares = (hectares * 100).toInt();
  return '$ares ares';
}
