/// Paletas disponibles. El color base alimenta toda la app (botones, estrellas de puntos, gráficas).
class Palette {
  const Palette(this.id, this.seed);
  final String id;
  final int seed;
}

const List<Palette> palettes = [
  Palette('lavender', 0xFFBDA8EE),
  Palette('rose', 0xFFF4A6C8),
  Palette('mint', 0xFF8FD5BC),
  Palette('peach', 0xFFF8B88B),
  Palette('sky', 0xFF9CC5F5),
  Palette('butter', 0xFFF2D16B),
];

const List<int> memberColors = [
  0xFFE07A3F, 0xFF4C8DFF, 0xFF3DBE8B, 0xFFE0558F, 0xFF9B6BFF, 0xFFF2B531, 0xFF26A6B0, 0xFFB0735A,
];

/// Identificadores de módulos (se pueden activar/desactivar por dinámica).
const List<String> moduleIds = [
  'tasks', 'training', 'rewards', 'rules', 'checkin', 'journal', 'consent', 'scenes', 'gear',
];

const List<String> taskCategoryIds = [
  'routine', 'training', 'obedience', 'care', 'play', 'social', 'wellbeing', 'communication',
];

const List<String> commandCategoryIds = ['basic', 'obedience', 'tricks', 'protocol', 'play', 'home'];
