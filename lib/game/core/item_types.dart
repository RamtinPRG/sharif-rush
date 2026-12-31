/// Height requirements relative to the runner's jump apex.
enum ObstacleType {
  cone(0.35),
  crate(0.50),
  bin(0.70);

  const ObstacleType(this.jumpClearance);

  final double jumpClearance;
}

enum CollectibleType {
  notes(5),
  book(10),
  coffee(15),
  phone(20),
  laptop(30),
  studentCard(50);

  const CollectibleType(this.coinValue);

  final int coinValue;
}
