class Expense {
  final int? id;
  final String remoteId;
  final String productName;
  final double price;
  final String imageUrl;
  final DateTime timestamp;
  final bool pendingSync;

  const Expense({
    this.id,
    required this.remoteId,
    required this.productName,
    required this.price,
    required this.imageUrl,
    required this.timestamp,
    this.pendingSync = true,
  });

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'remote_id': remoteId,
      'product_name': productName,
      'price': price,
      'image_url': imageUrl,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'pending_sync': pendingSync ? 1 : 0,
    };
  }

  factory Expense.fromMap(Map<String, Object?> map) {
    return Expense(
      id: map['id'] as int?,
      remoteId: map['remote_id'] as String,
      productName: map['product_name'] as String,
      price: (map['price'] as num).toDouble(),
      imageUrl: map['image_url'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      pendingSync: (map['pending_sync'] as int) == 1,
    );
  }

  factory Expense.fromSupabaseMap(Map<String, dynamic> map) {
    return Expense(
      remoteId: map['id'] as String,
      productName: map['product_name'] as String,
      price: (map['price'] as num).toDouble(),
      imageUrl: map['image_url'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
      pendingSync: false,
    );
  }

  List<dynamic> toCsvRow() {
    return [productName, price, imageUrl, timestamp.toIso8601String()];
  }
}
