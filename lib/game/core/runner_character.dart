/// Cosmetic characters use stable IDs in the saved profile. They all share
/// the same movement, jump, lives and hitbox.
enum RunnerCharacter {
  student('student', 'Student', 'Blue hoodie & yellow backpack', 0),
  athlete('athlete', 'Athlete', 'Burgundy varsity jacket', 150),
  scholar('scholar', 'Scholar', 'Teal hijab & cream coat', 350),
  hacker('hacker', 'Hacker', 'Charcoal streetwear', 650),
  explorer('explorer', 'Explorer', 'Orange vest & bucket hat', 1000);

  const RunnerCharacter(this.id, this.label, this.description, this.price);

  final String id;
  final String label;
  final String description;
  final int price;

  bool get isDefault => this == student;

  static RunnerCharacter? fromId(Object? id) {
    for (final character in values) {
      if (character.id == id) return character;
    }
    return null;
  }
}
