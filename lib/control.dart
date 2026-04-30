import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class IotControlPage extends StatefulWidget {
  const IotControlPage({super.key});

  @override
  State<IotControlPage> createState() => _IotControlPageState();
}

class _IotControlPageState extends State<IotControlPage> {

  final DatabaseReference _database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: "https://jm26ass3-default-rtdb.asia-southeast1.firebasedatabase.app",
  ).ref();

  bool ledSwitch    = false;
  bool buzzerSwitch = false;

  // ── Snackbar helper ───────────────────────────────────────────
  void _showSnackbar({
    required String device,
    required bool isOn,
    required IconData icon,
    required Color color,
  }) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
        content: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    isOn ? 'Turned on' : 'Turned off',
                    style: TextStyle(
                      color: isOn
                          ? const Color(0xFF6BCB77)
                          : const Color(0xFFFF6B6B),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: (isOn
                    ? const Color(0xFF6BCB77)
                    : const Color(0xFFFF6B6B))
                    .withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isOn ? 'ON' : 'OFF',
                style: TextStyle(
                  color: isOn
                      ? const Color(0xFF6BCB77)
                      : const Color(0xFFFF6B6B),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Firebase listeners ────────────────────────────────────────
  void readSwitchStatus() {
    _database.child('control/led').onValue.listen((event) {
      setState(() {
        ledSwitch = event.snapshot.value as bool? ?? false;
      });
    });

    _database.child('control/buzzer').onValue.listen((event) {
      setState(() {
        buzzerSwitch = event.snapshot.value as bool? ?? false;
      });
    });
  }

  void updateLedSwitch(bool value) {
    _database.child('control/led').set(value);
    setState(() {
      ledSwitch = value;
    });
    _showSnackbar(
      device: 'LED',
      isOn: value,
      icon: Icons.lightbulb_outline_rounded,
      color: const Color(0xFF4A00A8),
    );
  }

  void updateBuzzerSwitch(bool value) {
    _database.child('control/buzzer').set(value);
    setState(() {
      buzzerSwitch = value;
    });
    _showSnackbar(
      device: 'Buzzer',
      isOn: value,
      icon: Icons.notifications_outlined,
      color: const Color(0xFFE07000),
    );
  }

  @override
  void initState() {
    super.initState();
    readSwitchStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F0FA),
      appBar: AppBar(
        title: const Text(
          'IoT Control',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF4A00A8),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Padding(
              padding: EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                'DEVICES',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF7A6FA0),
                  letterSpacing: 0.8,
                ),
              ),
            ),

            _DeviceCard(
              label: 'LED',
              subtitle: ledSwitch ? 'On' : 'Off',
              icon: Icons.lightbulb_outline_rounded,
              iconColor: const Color(0xFF4A00A8),
              iconBgColor: const Color(0xFFEEEDFE),
              value: ledSwitch,
              onChanged: updateLedSwitch,
            ),

            const SizedBox(height: 14),

            _DeviceCard(
              label: 'Buzzer',
              subtitle: buzzerSwitch ? 'On' : 'Off',
              icon: Icons.notifications_outlined,
              iconColor: const Color(0xFFE07000),
              iconBgColor: const Color(0xFFFFF0E6),
              value: buzzerSwitch,
              onChanged: updateBuzzerSwitch,
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ── Reusable device card widget ───────────────────────────────────────────────

class _DeviceCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _DeviceCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF4A00A8).withOpacity(0.08),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF7A6FA0),
                  ),
                ),
              ],
            ),
          ),
          CupertinoSwitch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF6C2BD9),
          ),
        ],
      ),
    );
  }
}