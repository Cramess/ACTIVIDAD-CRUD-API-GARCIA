class Profesor {
  int? id;
  String nombre;
  String apellido;
  String especialidad;
  String aula;

  Profesor({
    this.id,
    required this.nombre,
    required this.apellido,
    required this.especialidad,
    required this.aula,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'especialidad': especialidad,
      'aula': aula,
    };
  }

  factory Profesor.fromMap(Map<String, dynamic> map) {
    return Profesor(
      id: map['id'],
      nombre: map['nombre'],
      apellido: map['apellido'],
      especialidad: map['especialidad'],
      aula: map['aula'],
    );
  }

  String get nombreCompleto => '$nombre $apellido';

  String get inicial => nombre.isNotEmpty ? nombre[0].toUpperCase() : '?';
}
