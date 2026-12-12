import 'package:material_ui/material_ui.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:sh_delivery_path/sh_delivery_path.dart';

const _englishStops = [
  Location(
    name: 'Warehouse',
    description: 'Picked up 08:10',
    state: LocationState.completed,
    icon: HugeIcons.strokeRoundedWarehouse,
  ),
  Location(
    name: 'Sorting hub',
    description: 'Arrived 10:45. Leaves on the next van to your area.',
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
];

const _arabicStops = [
  Location(
    name: 'المستودع',
    description: 'تم الاستلام الساعة 08:10',
    state: LocationState.completed,
    icon: HugeIcons.strokeRoundedWarehouse,
  ),
  Location(
    name: 'مركز الفرز',
    description: 'وصلت الساعة 10:45 وستغادر مع المركبة التالية إلى منطقتك.',
    state: LocationState.current,
  ),
  Location(
    name: 'خرجت للتوصيل',
    state: LocationState.pending,
    icon: HugeIcons.strokeRoundedTruck,
  ),
  Location(
    name: 'العميل',
    description: 'الوصول المتوقع قبل الساعة 18:00',
    state: LocationState.pending,
    icon: HugeIcons.strokeRoundedHome01,
  ),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.dark, required this.onToggleDark});

  final bool dark;
  final VoidCallback onToggleDark;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _arabic = false;
  bool _horizontal = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Delivery path'),
        actions: [
          TextButton(
            onPressed: () => setState(() => _arabic = !_arabic),
            child: Text(_arabic ? 'English' : 'العربية'),
          ),
          IconButton(
            onPressed: () => setState(() => _horizontal = !_horizontal),
            tooltip: _horizontal ? 'Show vertically' : 'Show horizontally',
            icon: Icon(_horizontal ? Icons.swap_vert : Icons.swap_horiz),
          ),
          IconButton(
            onPressed: widget.onToggleDark,
            tooltip: widget.dark ? 'Use light theme' : 'Use dark theme',
            icon: Icon(widget.dark ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: SafeArea(
        child: Directionality(
          textDirection: _arabic ? TextDirection.rtl : TextDirection.ltr,
          child: DeliveryPath(
            // Start over when the language or layout changes.
            key: ValueKey((_arabic, _horizontal)),
            locations: _arabic ? _arabicStops : _englishStops,
            axis: _horizontal ? Axis.horizontal : Axis.vertical,
            scrollable: true,
            padding: const EdgeInsets.all(16),
            currentStyle: const TextStyle(fontWeight: FontWeight.bold),
            stateStyles: const {
              LocationState.current: LocationStateStyle(glow: true),
              LocationState.pending: LocationStateStyle(dashed: true),
            },
          ),
        ),
      ),
    );
  }
}
