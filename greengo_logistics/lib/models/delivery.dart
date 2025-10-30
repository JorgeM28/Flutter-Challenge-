class Delivery {
  final String id;
  final String customerName;
  final String address;
  final String distributorId;
  bool isCompleted;

  Delivery({
    required this.id,
    required this.customerName,
    required this.address,
    required this.distributorId,
    this.isCompleted = false,
  });
}
