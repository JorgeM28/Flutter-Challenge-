import 'package:flutter/material.dart';
import '../models/delivery.dart';
import '../services/delivery_service.dart';

class SupervisorScreen extends StatefulWidget {
  @override
  _SupervisorScreenState createState() => _SupervisorScreenState();
}

class _SupervisorScreenState extends State<SupervisorScreen> {
  final DeliveryService _deliveryService = DeliveryService();
  List<Delivery> allDeliveries = [];

  @override
  void initState() {
    super.initState();
    _loadDeliveries();
  }

  void _loadDeliveries() {
    setState(() {
      allDeliveries = _deliveryService.getAllDeliveries();
    });
  }

  void _showAddDeliveryDialog() {
    final customerController = TextEditingController();
    final addressController = TextEditingController();
    String selectedDistributor = 'dist1';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.add_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('📦 Nueva Entrega'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: customerController,
              decoration: InputDecoration(
                labelText: 'Nombre del Cliente',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: addressController,
              decoration: InputDecoration(
                labelText: 'Dirección',
                prefixIcon: Icon(Icons.location_on),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(10),
              ),
              child: StatefulBuilder(
                builder: (context, setState) {
                  return DropdownButton<String>(
                    value: selectedDistributor,
                    isExpanded: true,
                    underline: SizedBox(),
                    items: _deliveryService.getAvailableDistributors().map((distributorId) {
                      return DropdownMenuItem<String>(
                        value: distributorId,
                        child: Row(
                          children: [
                            Icon(Icons.delivery_dining, color: Colors.green),
                            SizedBox(width: 8),
                            Text(_deliveryService.getDistributorName(distributorId)),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedDistributor = value!;
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (customerController.text.isNotEmpty && addressController.text.isNotEmpty) {
                _deliveryService.addDelivery(
                  customerController.text,
                  addressController.text,
                  selectedDistributor,
                );
                Navigator.pop(context);
                _loadDeliveries();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white),
                        SizedBox(width: 8),
                        Text('✅ Nueva entrega agregada exitosamente'),
                      ],
                    ),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: Text('Agregar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final completionPercentage = _deliveryService.getCompletionPercentage();
    final completedCount = _deliveryService.getCompletedCount();
    final totalCount = allDeliveries.length;
    final pendingCount = totalCount - completedCount;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              child: Text('👨‍💼', style: TextStyle(fontSize: 20)),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Panel Supervisor', style: TextStyle(fontSize: 16)),
                Text('Monitoreo en tiempo real', style: TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: _showAddDeliveryDialog,
          ),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadDeliveries,
          ),
        ],
      ),
      body: Column(
        children: [
          // Dashboard compacto
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade400, Colors.blue.shade600],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                // Progreso circular más pequeño
                Container(
                  width: 70,
                  height: 70,
                  child: Stack(
                    children: [
                      CircularProgressIndicator(
                        value: completionPercentage,
                        strokeWidth: 6,
                        backgroundColor: Colors.white30,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                      ),
                      Center(
                        child: Text(
                          '${(completionPercentage * 100).toInt()}%',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.dashboard, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Dashboard General',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        '$completedCount de $totalCount entregas completadas',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Tarjetas de estadísticas más compactas
          Padding(
            padding: EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade300),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.pending_actions, color: Colors.orange, size: 24),
                        SizedBox(height: 4),
                        Text(
                          '$pendingCount',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                        Text('Pendientes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade300),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 24),
                        SizedBox(height: 4),
                        Text(
                          '$completedCount',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        Text('Completadas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade300),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.inventory, color: Colors.blue, size: 24),
                        SizedBox(height: 4),
                        Text(
                          '$totalCount',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Encabezado de lista más compacto
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16),
            padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.list_alt, color: Colors.blue, size: 20),
                SizedBox(width: 8),
                Text(
                  'Entregas en Tiempo Real',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                Spacer(),
                GestureDetector(
                  onTap: _showAddDeliveryDialog,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, color: Colors.white, size: 12),
                        SizedBox(width: 4),
                        Text(
                          'Agregar',
                          style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Live',
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8),
          // Lista con más espacio
          Expanded(
            child: ListView.builder(
              itemCount: allDeliveries.length,
              itemBuilder: (context, index) {
                final delivery = allDeliveries[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                  elevation: delivery.isCompleted ? 2 : 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: delivery.isCompleted 
                        ? LinearGradient(colors: [Colors.green.shade50, Colors.green.shade100])
                        : LinearGradient(colors: [Colors.white, Colors.blue.shade50]),
                    ),
                    child: ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 20,
                        backgroundColor: delivery.isCompleted ? Colors.green : Colors.orange,
                        child: Icon(
                          delivery.isCompleted ? Icons.check : Icons.pending,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        delivery.customerName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          decoration: delivery.isCompleted ? TextDecoration.lineThrough : null,
                          color: delivery.isCompleted ? Colors.grey : null,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(delivery.address, style: TextStyle(fontSize: 12)),
                          Row(
                            children: [
                              Icon(Icons.person, size: 12, color: Colors.grey[600]),
                              SizedBox(width: 4),
                              Text(
                                '${delivery.distributorId}',
                                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                              ),
                              if (delivery.isCompleted) ...[
                                SizedBox(width: 8),
                                Text(
                                  '✅ +10 pts',
                                  style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 10),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            delivery.isCompleted ? Icons.check_circle : Icons.access_time,
                            color: delivery.isCompleted ? Colors.green : Colors.orange,
                            size: 24,
                          ),
                          Text(
                            delivery.isCompleted ? 'LISTO' : 'PENDIENTE',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: delivery.isCompleted ? Colors.green : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      // FloatingActionButton con estadísticas
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.analytics, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('📊 Resumen Ejecutivo'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('🎯 Eficiencia General: ${(completionPercentage * 100).toInt()}%'),
                  SizedBox(height: 8),
                  Text('✅ Entregas Completadas: $completedCount'),
                  Text('⏳ Entregas Pendientes: $pendingCount'),
                  Text('📦 Total de Entregas: $totalCount'),
                  SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: completionPercentage,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cerrar'),
                ),
              ],
            ),
          );
        },
        icon: Icon(Icons.analytics),
        label: Text('Estadísticas'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
    );
  }
}
