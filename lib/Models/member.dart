import 'util.dart';

enum MemberRole { handler, pet, switcher, other }

class Member {
  Member({
    String? id,
    required this.name,
    this.emoji = '🐾',
    this.color = 0xFFE07A3F,
    this.role = MemberRole.pet,
    this.title = '',
    this.petName = '',
    this.species = '',
    this.pronouns = '',
    this.address = '',
    this.traits = const [],
    this.treats = const [],
    this.aftercare = '',
    this.notes = '',
  }) : id = id ?? newId();

  final String id;
  String name;
  String emoji;
  int color;
  MemberRole role;
  String title; // Dom: master, mistress, dominant, dominatrix, daddy, mommy o texto propio. Sub: 'sub' o vacío
  String petName; // nombre en el rol (ej. "Rex")
  String species; // mascota: puppy, bunny, kitty o texto propio; vacío = solo sub
  String pronouns;
  String address; // cómo prefiere que le llamen
  List<String> traits; // personalidad
  List<String> treats; // gustos / premios
  String aftercare; // qué necesita después
  String notes;

  bool get isPetLike => role == MemberRole.pet || role == MemberRole.switcher;
  bool get isHandlerLike => role == MemberRole.handler || role == MemberRole.switcher;

  /// Nombre visible: nombre de rol si existe.
  String get display => petName.isNotEmpty ? petName : name;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'color': color,
        'role': role.name,
        'title': title,
        'petName': petName,
        'species': species,
        'pronouns': pronouns,
        'address': address,
        'traits': traits,
        'treats': treats,
        'aftercare': aftercare,
        'notes': notes,
      };

  factory Member.fromJson(Map<String, dynamic> j) => Member(
        id: jStr(j, 'id'),
        name: jStr(j, 'name', 'Sin nombre'),
        emoji: jStr(j, 'emoji', '🐾'),
        color: jInt(j, 'color', 0xFFE07A3F),
        role: MemberRole.values.firstWhere((r) => r.name == jStr(j, 'role'),
            orElse: () => MemberRole.other),
        title: jStr(j, 'title'),
        petName: jStr(j, 'petName'),
        species: jStr(j, 'species'),
        pronouns: jStr(j, 'pronouns'),
        address: jStr(j, 'address'),
        traits: jStrList(j, 'traits'),
        treats: jStrList(j, 'treats'),
        aftercare: jStr(j, 'aftercare'),
        notes: jStr(j, 'notes'),
      );
}
