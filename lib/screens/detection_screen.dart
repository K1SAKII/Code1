import 'dart:io';
import 'package:flutter/material.dart';
import 'navbar_screen.dart';

class DetectionScreen extends StatefulWidget {
  const DetectionScreen({super.key});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  int _selectedIndex = 2;

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final imagePath = ModalRoute.of(context)?.settings.arguments as String?;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: const Text("AI Detection"),
        centerTitle: false,
        elevation: 1,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: imagePath != null
                  ? Image.file(
                      File(imagePath),
                      height: 180,
                      fit: BoxFit.contain,
                    )
                  : Image.asset(
                      'assets/images/Milkfish.png',
                      height: 180,
                      fit: BoxFit.contain,
                    ),
            ),
            const SizedBox(height: 16),
            const Text(
              "The fish in the image is a milkfish (Chanos chanos). It's a popular fish in Southeast Asia and the Pacific, especially in countries like the Philippines, Indonesia, and Taiwan. Here are some quick facts about it:",
            ),
            const SizedBox(height: 12),
            const Text("• Habitat: Warm coastal waters and often farmed in brackish water fishponds."),
            const Text("• Diet: Primarily algae and small organic particles."),
            const Text("• Culinary use: Known locally as bangus in the Philippines, it's celebrated for its soft, flavorful flesh—though it has a lot of tiny bones!"),

            const Spacer(),

            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Ask anything about marine species",
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
