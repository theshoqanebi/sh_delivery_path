import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:sh_delivery_path/sh_delivery_path.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery path')),
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(8),
            child: DeliveryPath(
              locations: const [
                Location(
                  name: 'Warehouse',
                  description: 'Picked up 08:10',
                  state: LocationState.completed,
                  icon: HugeIcons.strokeRoundedWarehouse,
                ),
                Location(
                  name: 'Sorting hub',
                  description: 'Arrived 10:45',
                  state: LocationState.current,
                ),
                Location(
                  name: 'Out for delivery',
                  state: LocationState.pending,
                  icon: HugeIcons.strokeRoundedTruck,
                ),
                Location(
                  name: 'Customer',
                  description: 'Expected by 18:00',
                  state: LocationState.pending,
                  icon: HugeIcons.strokeRoundedHome01,
                ),
              ],
              pendingColor: Colors.grey,
              currentColor: Colors.blue,
              completedColor: Colors.green,
              currentStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}
