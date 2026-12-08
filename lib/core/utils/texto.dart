/// Muestra los valores guardados en minúscula (gato, joven...) con la
/// primera letra en mayúscula, sin cambiar lo que se guarda en la base.
extension TextoCapitalizado on String {
  String get capitalizada =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}
