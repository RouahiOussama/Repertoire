class Contact {
  final int? id;
  final String nom, prenom, telephone;

  const Contact({
    this.id,
    required this.nom,
    required this.prenom,
    required this.telephone,
  });

  const Contact.anonyme()
      : id = null,
        nom = 'Inconnu',
        prenom = '',
        telephone = '';

  String get nomComplet => '$prenom $nom';

  Contact copyWith({
    int? id,
    String? nom,
    String? prenom,
    String? telephone,
  }) =>
      Contact(
        id: id ?? this.id,
        nom: nom ?? this.nom,
        prenom: prenom ?? this.prenom,
        telephone: telephone ?? this.telephone,
      );

  factory Contact.fromJson(Map<String, dynamic> j) {
    return Contact(
      id: j['id'] as int?,
      nom: j['nom'] as String,
      prenom: j['prenom'] as String,
      telephone: j['telephone'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'nom': nom,
        'prenom': prenom,
        'telephone': telephone,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Contact &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nom == other.nom &&
          prenom == other.prenom &&
          telephone == other.telephone;

  @override
  int get hashCode => Object.hash(id, nom, prenom, telephone);

  @override
  String toString() => 'Contact($id, $nomComplet, $telephone)';
}

List<Contact> chercher(List<Contact> liste, String q) {
  final m = q.toLowerCase();
  return liste
      .where((c) =>
          c.nomComplet.toLowerCase().contains(m) ||
          c.telephone.toLowerCase().contains(m))
      .toList();
}
