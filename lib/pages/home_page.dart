import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  final Function(int) onMenuSelected;

  const HomePage({super.key, required this.onMenuSelected});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Halo, User!", style: TextStyle(fontSize: 16, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 5),
                      Text("TaskApp", style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: colorScheme.onBackground, height: 1.2)),
                    ],
                  ),
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Icon(Icons.person_rounded, color: colorScheme.onPrimaryContainer),
                  )
                ],
              ),
              
              const SizedBox(height: 40),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  // gradient: LinearGradient(
                  //   colors: [colorScheme.primary, colorScheme.secondary],
                  //   begin: Alignment.topLeft, end: Alignment.bottomRight,
                  // ),
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [BoxShadow(color: colorScheme.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Produktivitas", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 5),
                          const Text("Kelola waktumu,\nraih mimpimu.", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    Icon(Icons.rocket_launch_rounded, size: 50, color: Colors.white.withOpacity(0.8)),
                  ],
                ),
              ),

              const SizedBox(height: 30),
              Text("Menu Utama", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.onBackground)),
              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: _buildMenuCard(
                      context,
                      title: "Tugas",
                      desc: "Cek to-do list",
                      icon: Icons.check_circle_rounded,
                      color: Colors.orange,
                      onTap: () => onMenuSelected(1),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildMenuCard(
                      context,
                      title: "Catatan",
                      desc: "Tulis catatanmu",
                      icon: Icons.sticky_note_2_rounded,
                      color: Colors.purple,
                      onTap: () => onMenuSelected(2),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, {
    required String title, 
    required String desc, 
    required IconData icon, 
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 15),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(desc, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: Icon(Icons.arrow_forward_rounded, size: 20, color: Colors.grey.shade300),
            )
          ],
        ),
      ),
    );
  }
}