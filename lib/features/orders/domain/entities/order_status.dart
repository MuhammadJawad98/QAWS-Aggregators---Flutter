enum OrderStatus {
  pending,
  submitted;

  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.submitted:
        return 'Submitted';
    }
  }

  static OrderStatus parse(dynamic value) {
    final raw = value?.toString().trim().toLowerCase() ?? '';
    if (raw == 'submitted') return OrderStatus.submitted;
    return OrderStatus.pending;
  }
}

enum OrderSort {
  newest,
  oldest,
  displayId,
  source;

  String get label {
    switch (this) {
      case OrderSort.newest:
        return 'Newest';
      case OrderSort.oldest:
        return 'Oldest';
      case OrderSort.displayId:
        return 'Order ID';
      case OrderSort.source:
        return 'Source';
    }
  }
}
