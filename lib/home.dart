import 'package:flutter/material.dart';
import 'package:azimassma/control.dart';
import 'package:azimassma/monitor.dart';
import 'package:azimassma/login.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F0FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A00A8),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Home',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage()),
                );
              },
              icon: const Icon(Icons.logout_rounded, color: Color(0xFFFF6B6B)),
              tooltip: 'Logout',
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Avatar + welcome ─────────────────────────────────
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4A00A8),
                        shape: BoxShape.circle,
                      ),
                      clipBehavior: Clip.hardEdge, // clips the GIF into the circle shape
                      child: Image.asset(
                        'assets/17905751.gif',
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Welcome',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // ── Monitor Page button ───────────────────────────────
              _NavCard(
                icon: Icons.monitor_heart_rounded,
                iconColor: const Color(0xFF0F6E56),
                iconBg: const Color(0xFFE1F5EE),
                title: 'Monitor page',
                subtitle: 'Temp, humidity & gas',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const IotMonitorPage()),
                  );
                },
              ),

              const SizedBox(height: 10),

              // ── Control Page button ───────────────────────────────
              _NavCard(
                icon: Icons.tune_rounded,
                iconColor: const Color(0xFF4A00A8),
                iconBg: const Color(0xFFEEEDFE),
                title: 'Control page',
                subtitle: 'LED & buzzer switches',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const IotControlPage()),
                  );
                },
              ),

              const SizedBox(height: 20),

            ],
          ),
        ),
      ),
    );
  }
}

// ── Reusable nav card ─────────────────────────────────────────
class _NavCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _NavCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFF4A00A8).withOpacity(0.08),
            width: 0.5,
          ),
        ),
        child: Row(
          children: [
            // Icon chip
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7A6FA0),
                    ),
                  ),
                ],
              ),
            ),

            // Chevron
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFFC4BCE0),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}