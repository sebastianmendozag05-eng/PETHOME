class Animal {
  final String id;
  final String nombre;
  final String especie; // 'perro' | 'gato'
  final String edad; // 'cría' | 'joven' | 'adulto'
  final String tamano; // 'pequeño' | 'mediano' | 'grande'
  final String origen; // 'particular' | 'albergue'
  final String descripcion;
  final String imagen; // ruta en assets/images/
  final String contacto;
  final List<String> requisitos;
  final String ownerId; // uid de quien publicó ('' en datos locales)
  final String photoUrl; // URL en Firebase Storage ('' si usa assets)
  final int? createdAt; // millisecondsSinceEpoch

  const Animal({
    required this.id,
    required this.nombre,
    required this.especie,
    required this.edad,
    required this.tamano,
    required this.origen,
    required this.descripcion,
    required this.imagen,
    required this.contacto,
    required this.requisitos,
    this.ownerId = '',
    this.photoUrl = '',
    this.createdAt,
  });

  /// Foto a mostrar: la de Storage si existe, si no la de assets.
  String get foto => photoUrl.isNotEmpty ? photoUrl : imagen;

  factory Animal.fromJson(Map<String, dynamic> json) => Animal.fromMap(json);

  // Sirve para el JSON local y para los documentos de Firestore.
  // En Firestore el id es el del documento, por eso es opcional aquí.
  factory Animal.fromMap(Map<String, dynamic> json, {String? id}) => Animal(
    id: id ?? json['id'] as String,
    nombre: json['nombre'] as String,
    especie: json['especie'] as String,
    edad: json['edad'] as String,
    tamano: json['tamano'] as String,
    origen: json['origen'] as String,
    descripcion: json['descripcion'] as String,
    imagen: json['imagen'] as String,
    contacto: json['contacto'] as String,
    requisitos: List<String>.from(json['requisitos'] as List),
    ownerId: json['ownerId'] as String? ?? '',
    photoUrl: json['photoUrl'] as String? ?? '',
    createdAt: json['createdAt'] as int?,
  );

  Map<String, dynamic> toMap() => {
    'nombre': nombre,
    'especie': especie,
    'edad': edad,
    'tamano': tamano,
    'origen': origen,
    'descripcion': descripcion,
    'imagen': imagen,
    'contacto': contacto,
    'requisitos': requisitos,
    'ownerId': ownerId,
    'photoUrl': photoUrl,
    'createdAt': createdAt,
  };
}