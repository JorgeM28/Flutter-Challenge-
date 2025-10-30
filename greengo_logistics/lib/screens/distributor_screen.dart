import 'package:flutter/material.dart';
import '../models/delivery.dart';
import '../services/delivery_service.dart';

class DistributorScreen extends StatefulWidget {
  final String? distributorId;
  final String? distributorName;
  
  DistributorScreen({this.distributorId, this.distributorName});
  
  @override
  _DistributorScreenState createState() => _DistributorScreenState();
}

class _DistributorScreenState extends State<DistributorScreen> with TickerProviderStateMixin {
  final DeliveryService _deliveryService = DeliveryService();
  List<Delivery> deliveries = [];
  
  // NUEVO: Controladores de animación
  late AnimationController _celebrationController;
  late AnimationController _progressController;
  late Animation<double> _bounceAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    deliveries = _deliveryService.getDeliveriesForDistributor(widget.distributorId ?? 'dist1');
    
    // Inicializar animaciones
    _celebrationController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _progressController = AnimationController(
      duration: Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _bounceAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _celebrationController, curve: Curves.elasticOut),
    );
    
    _rotationAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _celebrationController, curve: Curves.easeInOut),
    );
    
    _progressController.forward();
  }

  void _markAsCompleted(String deliveryId) {
    setState(() {
      _deliveryService.markAsCompleted(deliveryId);
    });
    
    // NUEVO: Animación de celebración
    _celebrationController.forward().then((_) {
      _celebrationController.reverse();
    });
    
    // NUEVO: Confetti y efectos especiales
    _showCelebrationDialog();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.celebration, color: Colors.white),
            SizedBox(width: 8),
            Text('🎉 ¡+10 puntos! Entrega completada'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showCelebrationDialog() {
    final stats = _deliveryService.getDistributorStats(widget.distributorId ?? 'dist1');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.star, color: Colors.orange),
            SizedBox(width: 8),
            Text('¡Entrega Completada!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🎉 ¡Felicitaciones!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text('Has ganado 10 puntos'),
            Text('Total: ${stats['points']} puntos'),
            Text('Rango: ${stats['rank']}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('¡Genial!'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingDeliveries = deliveries.where((d) => !d.isCompleted).toList();
    final completedDeliveries = deliveries.where((d) => d.isCompleted).toList();
    final stats = _deliveryService.getDistributorStats(widget.distributorId ?? 'dist1');

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              child: Text('🚴‍♂️', style: TextStyle(fontSize: 20)),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${widget.distributorName ?? 'Repartidor'}', style: TextStyle(fontSize: 16)),
                Text('${stats['rank']}', style: TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          // NUEVO: Puntuación animada
          AnimatedBuilder(
            animation: _bounceAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _bounceAnimation.value,
                child: Container(
                  margin: EdgeInsets.all(8),
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [Colors.orange, Colors.amber]),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: Colors.orange.withOpacity(0.3), blurRadius: 8),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text('${stats['points']}', 
                           style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // NUEVO: Dashboard premium con progreso circular
          AnimatedBuilder(
            animation: _progressController,
            builder: (context, child) {
              return Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green.shade400, Colors.green.shade600],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Text('${pendingDeliveries.length}', 
                               style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                          Text('Pendientes', style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                    // Progreso circular animado
                    Container(
                      width: 100,
                      height: 100,
                      child: Stack(
                        children: [
                          CircularProgressIndicator(
                            value: stats['percentage'] * _progressController.value,
                            strokeWidth: 10,
                            backgroundColor: Colors.white30,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
                          ),
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${(stats['percentage'] * 100).toInt()}%',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  'COMPLETO',
                                  style: TextStyle(color: Colors.white70, fontSize: 10),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text('${completedDeliveries.length}', 
                               style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                          Text('Completadas', style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          // Lista mejorada con efectos Hero
          Expanded(
            child: ListView.builder(
              itemCount: deliveries.length,
              itemBuilder: (context, index) {
                final delivery = deliveries[index];
                return Hero(
                  tag: 'delivery_${delivery.id}',
                  child: Card(
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    elevation: delivery.isCompleted ? 2 : 8,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        gradient: delivery.isCompleted 
                          ? LinearGradient(colors: [Colors.green.shade50, Colors.green.shade100])
                          : LinearGradient(colors: [Colors.white, Colors.orange.shade50]),
                      ),
                      child: ListTile(
                        leading: AnimatedContainer(
                          duration: Duration(milliseconds: 500),
                          child: CircleAvatar(
                            backgroundColor: delivery.isCompleted ? Colors.green : Colors.orange,
                            child: AnimatedRotation(
                              turns: delivery.isCompleted ? 1 : 0,
                              duration: Duration(milliseconds: 500),
                              child: Icon(
                                delivery.isCompleted ? Icons.check : Icons.delivery_dining,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        title: Text(
                          delivery.customerName,
                          style: TextStyle(
                            decoration: delivery.isCompleted ? TextDecoration.lineThrough : null,
                            color: delivery.isCompleted ? Colors.grey : null,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(delivery.address),
                            if (delivery.isCompleted)
                              Text('✅ Entregado (+10 pts)', 
                                   style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        trailing: delivery.isCompleted
                            ? Icon(Icons.check_circle, color: Colors.green, size: 30)
                            : AnimatedContainer(
                                duration: Duration(milliseconds: 200),
                                child: ElevatedButton.icon(
                                  onPressed: () => _markAsCompleted(delivery.id),
                                  icon: Icon(Icons.check),
                                  label: Text('Entregar'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                    elevation: 4,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      // NUEVO: FloatingActionButton de celebración final
      floatingActionButton: completedDeliveries.length == deliveries.length
          ? AnimatedBuilder(
              animation: _rotationAnimation,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _rotationAnimation.value * 6.28,
                  child: FloatingActionButton.extended(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('🏆 ¡FELICITACIONES!'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('¡Has completado todas tus entregas!', 
                                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              SizedBox(height: 10),
                              Text('🎉 Eres un repartidor estrella ⭐'),
                              Text('Total ganado: ${stats['points']} puntos'),
                              Text('Rango alcanzado: ${stats['rank']}'),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text('¡INCREÍBLE!'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: Icon(Icons.celebration),
                    label: Text('¡TODAS COMPLETADAS!'),
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                );
              },
            )
          : null,
    );
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    _progressController.dispose();
    super.dispose();
  }
}
