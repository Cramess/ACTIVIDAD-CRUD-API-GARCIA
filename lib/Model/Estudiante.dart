class Estudiante {
  int? id;
  String nombre;
  String apellido;
  String carrera;
  String ciclo;
  String email;

  Estudiante({
    this.id,
    required this.nombre,
    required this.apellido,
    required this.carrera,
    required this.ciclo,
    required this.email,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'carrera': carrera,
      'ciclo': ciclo,
      'email': email,
    };
  }

  factory Estudiante.fromMap(Map<String, dynamic> map) {
    return Estudiante(
      id: map['id'],
      nombre: map['nombre'],
      apellido: map['apellido'],
      carrera: map['carrera'],
      ciclo: map['ciclo'],
      email: map['email'],
    );
  }

  String get nombreCompleto => '$nombre $apellido';

  String get inicial => nombre.isNotEmpty ? nombre[0].toUpperCase() : '?';
}
