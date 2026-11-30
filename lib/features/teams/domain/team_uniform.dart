// ================================================================
// UNIFORME DEL EQUIPO
// ================================================================
//
// teams/{teamId}:
//   uniformDescription     hasta 80 caracteres ("Rojo con franja negra")
//   uniformPrimaryColor    '#RRGGBB' (playera) o '' sin definir
//   uniformSecondaryColor  '#RRGGBB' (short o detalles) o '' sin definir
//
// Lo edita el encargado (o el administrador de la liga). Lo ven el
// equipo y el administrador. firestore.rules valida largo y formato.
// ================================================================

const int maxUniformDescriptionLength = 80;

/// Colores de uniforme más comunes en ligas amateur.
const List<UniformColorOption> uniformPalette = [
  UniformColorOption('#FFFFFF', 'Blanco'),
  UniformColorOption('#111111', 'Negro'),
  UniformColorOption('#C62828', 'Rojo'),
  UniformColorOption('#7B1F2B', 'Guinda'),
  UniformColorOption('#EF6C00', 'Naranja'),
  UniformColorOption('#F9C80E', 'Amarillo'),
  UniformColorOption('#2E7D32', 'Verde'),
  UniformColorOption('#00897B', 'Turquesa'),
  UniformColorOption('#1565C0', 'Azul'),
  UniformColorOption('#0D1B4C', 'Azul marino'),
  UniformColorOption('#6A1B9A', 'Morado'),
  UniformColorOption('#9E9E9E', 'Gris'),
];

class UniformColorOption {
  const UniformColorOption(this.hex, this.label);

  final String hex;
  final String label;

  /// Valor ARGB para Color(...).
  int get argb => colorValueFromHex(hex) ?? 0xFF9E9E9E;
}

/// true si es '' (sin definir) o '#RRGGBB'.
bool isValidUniformColor(String value) =>
    value.isEmpty || RegExp(r'^#[0-9A-F]{6}$').hasMatch(value);

/// '#C62828' -> 0xFFC62828; null si no es válido.
int? colorValueFromHex(String hex) {
  if (!RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(hex)) return null;
  return 0xFF000000 | int.parse(hex.substring(1), radix: 16);
}

/// Nombre del color de la paleta, o el código si no está.
String uniformColorLabel(String hex) {
  for (final option in uniformPalette) {
    if (option.hex == hex) return option.label;
  }
  return hex;
}

/// Limpia la descripción: una sola línea y del largo permitido.
String cleanUniformDescription(String value) {
  final clean = value.replaceAll(RegExp(r'\s+'), ' ').trim();
  return clean.length <= maxUniformDescriptionLength
      ? clean
      : clean.substring(0, maxUniformDescriptionLength);
}

/// "Playera roja, short negro" a partir de los colores, si no hay
/// descripción escrita.
String uniformSummary({
  required String description,
  required String primary,
  required String secondary,
}) {
  if (description.trim().isNotEmpty) return description.trim();

  final parts = <String>[
    if (primary.isNotEmpty)
      'Playera ${uniformColorLabel(primary).toLowerCase()}',
    if (secondary.isNotEmpty)
      'short ${uniformColorLabel(secondary).toLowerCase()}',
  ];

  return parts.join(', ');
}
