class ClassModel {
  final String id;
  final String nombre;
  final String nivel;
  final String horario;

  ClassModel({
    required this.id,
    required this.nombre,
    required this.nivel,
    required this.horario,
  });

  factory ClassModel.fromMap(Map<String, dynamic> map, String id) {
    return ClassModel(
      id: id,
      nombre: map['nombre'] ?? '',
      nivel: map['nivel'] ?? '',
      horario: map['horario'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nombre': nombre,
      'nivel': nivel,
      'horario': horario,
    };
  }
}
