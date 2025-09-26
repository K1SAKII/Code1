import 'package:flutter/material.dart';
import 'navbar_screen.dart';

class MarineLifeScreen extends StatefulWidget {
  const MarineLifeScreen({super.key});

  @override
  State<MarineLifeScreen> createState() => _MarineLifeScreenState();
}

class _MarineLifeScreenState extends State<MarineLifeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<Map<String, dynamic>> speciesData = [
    {
      'name': 'Milkfish',
      'img': 'assets/Milkfish.png',
      'quarters': ['156.56', '15.06', '39.77', '25.09'],
      'total': '236.48'
    },
    {
      'name': 'Tilapia',
      'img': 'assets/tilapia.png',
      'quarters': ['85.00', '92.30', '88.90', '91.50'],
      'total': '357.70'
    },
    {
      'name': 'Mackarel',
      'img': 'assets/mackarel.png',
      'quarters': ['180.50', '190.60', '170.20', '195.80'],
      'total': '737.10'
    },
    {
      'name': 'Sardines',
      'img': 'assets/sardine.png',
      'quarters': ['250.30', '275.60', '300.00', '285.40'],
      'total': '1,111.30'
    },
    {
      'name': 'Catfish',
      'img': 'assets/catfish.png',
      'quarters': ['60.10', '58.75', '63.20', '59.80'],
      'total': '241.85'
    },
    {
      'name': 'Carp',
      'img': 'assets/carp.png',
      'quarters': ['70.45', '75.60', '68.90', '73.30'],
      'total': '288.25'
    },
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    // Filter species based on search query
    final filteredSpecies = speciesData.where((specie) {
      final name = specie['name'].toString().toLowerCase();
      return name.contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marine Life'),
        centerTitle: false,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        leading: const BackButton(),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 3,
        onTap: (int index) {},
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search Specie',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade300,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.keyboard_arrow_down),
                  label: const Text("All"),
                ),
                IconButton(onPressed: () {}, icon: const Icon(Icons.tune)),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: filteredSpecies.length,
                itemBuilder: (context, index) {
                  final specie = filteredSpecies[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.asset(specie['img'], width: screenWidth * 0.15, height: screenWidth * 0.15),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(specie['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                              const Text('per Metric Ton'),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: List.generate(4, (q) => Flexible(child: Text(specie['quarters'][q], textAlign: TextAlign.center))),
                              ),
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Q1'), Text('Q2'), Text('Q3'), Text('Q4')
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('${specie['total']} Annual', style: const TextStyle(fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.open_in_new),
                          onPressed: () {},
                        )
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
