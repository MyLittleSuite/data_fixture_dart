/// A sealed hierarchy, nested, of final Models.
sealed class Payment {}

final class Cash extends Payment {
  Cash({required this.id, required this.amount});

  final int id;
  final double amount;
}

sealed class Electronic extends Payment {}

final class Card extends Electronic {
  Card({required this.id, required this.holder});

  final int id;
  final String holder;
}

final class Transfer extends Electronic {
  Transfer({required this.id, required this.iban});

  final int id;
  final String iban;
}
