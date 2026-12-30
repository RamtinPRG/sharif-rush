enum ObstacleType { cone, crate, bin }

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
