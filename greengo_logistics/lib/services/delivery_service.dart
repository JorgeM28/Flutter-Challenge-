import '../models/delivery.dart';

class DeliveryService {
  static final DeliveryService _instance = DeliveryService._internal();
  factory DeliveryService() => _instance;
  DeliveryService._internal();

  final List<Delivery> _deliveries = [
    Delivery(id: '1', customerName: 'Juan Pérez', address: 'Calle 10 #15-30', distributorId: 'dist1'),
    Delivery(id: '2', customerName: 'María García', address: 'Carrera 5 #20-45', distributorId: 'dist1'),
    Delivery(id: '3', customerName: 'Carlos López', address: 'Avenida 25 #8-12', distributorId: 'dist2'),
    Delivery(id: '4', customerName: 'Ana Martínez', address: 'Calle 15 #30-25', distributorId: 'dist1'),
    Delivery(id: '5', customerName: 'Luis Rodríguez', address: 'Carrera 12 #18-40', distributorId: 'dist2'),
  ];

  List<Delivery> getAllDeliveries() => List.from(_deliveries);

  List<Delivery> getDeliveriesForDistributor(String distributorId) {
    return _deliveries.where((d) => d.distributorId == distributorId).toList();
  }

  void markAsCompleted(String deliveryId) {
    final delivery = _deliveries.firstWhere((d) => d.id == deliveryId);
    delivery.isCompleted = true;
  }

  int getCompletedCount() => _deliveries.where((d) => d.isCompleted).length;

  double getCompletionPercentage() {
    if (_deliveries.isEmpty) return 0.0;
    return getCompletedCount() / _deliveries.length;
  }

  // NUEVO: Sistema de gamificación
  int getDistributorPoints(String distributorId) {
    final deliveries = getDeliveriesForDistributor(distributorId);
    return deliveries.where((d) => d.isCompleted).length * 10;
  }

  String getDistributorRank(String distributorId) {
    final points = getDistributorPoints(distributorId);
    if (points >= 50) return '🏆 Maestro';
    if (points >= 30) return '⭐ Experto';
    if (points >= 20) return '🥉 Avanzado';
    if (points >= 10) return '📈 Intermedio';
    return '🚀 Novato';
  }

  Map<String, dynamic> getDistributorStats(String distributorId) {
    final deliveries = getDeliveriesForDistributor(distributorId);
    final completed = deliveries.where((d) => d.isCompleted).length;
    final total = deliveries.length;
    
    return {
      'completed': completed,
      'total': total,
      'percentage': total > 0 ? (completed / total) : 0.0,
      'points': getDistributorPoints(distributorId),
      'rank': getDistributorRank(distributorId),
    };
  }

  // NUEVO: Método para agregar entregas
  void addDelivery(String customerName, String address, String distributorId) {
    final newId = (_deliveries.length + 1).toString();
    final newDelivery = Delivery(
      id: newId,
      customerName: customerName,
      address: address,
      distributorId: distributorId,
    );
    _deliveries.add(newDelivery);
  }

  // NUEVO: Obtener lista de repartidores disponibles
  List<String> getAvailableDistributors() {
    return ['dist1', 'dist2', 'dist3'];
  }

  // NUEVO: Obtener nombres de repartidores
  String getDistributorName(String distributorId) {
    switch (distributorId) {
      case 'dist1':
        return 'Carlos';
      case 'dist2':
        return 'María';
      case 'dist3':
        return 'Juan';
      default:
        return 'Repartidor';
    }
  }
}
