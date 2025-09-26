import 'package:flutter/material.dart';

class IllegalReportsPage extends StatefulWidget {
  const IllegalReportsPage({super.key});

  @override
  State<IllegalReportsPage> createState() => _IllegalReportsPageState();
}

class _IllegalReportsPageState extends State<IllegalReportsPage> {
  final List<Map<String, String>> reports = List.generate(50, (index) {
    return {
      'date': '2025-05-01 10:${(30 + index) % 60}'.padLeft(2, '0'),
      'location': 'Bonuan Beach, Dagupan',
      'type': 'Illegal Fishing',
      'status': index % 2 == 0 ? 'New' : 'In Progress',
    };
  });

  int _currentPage = 0;
  final int _reportsPerPage = 2;
  final int _pagesPerBlock = 3; // changed from 4 to 3

  List<Map<String, String>> get _paginatedReports {
    final start = _currentPage * _reportsPerPage;
    final end = (start + _reportsPerPage).clamp(0, reports.length);
    return reports.sublist(start, end);
  }

  int get _totalPages => (reports.length / _reportsPerPage).ceil();

  int get _currentBlockStart => (_currentPage ~/ _pagesPerBlock) * _pagesPerBlock;

  void _goToPage(int page) {
    if (page >= 0 && page < _totalPages) {
      setState(() => _currentPage = page);
    }
  }

  void _goToNextBlock() {
    int nextBlockStart = _currentBlockStart + _pagesPerBlock;
    if (nextBlockStart < _totalPages) {
      setState(() => _currentPage = nextBlockStart);
    }
  }

  void _goToPreviousBlock() {
    int previousBlockStart = _currentBlockStart - _pagesPerBlock;
    if (previousBlockStart >= 0) {
      setState(() => _currentPage = previousBlockStart);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Illegal Activities Reports'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search & Filter
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                      hintText: 'Search Reports',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.filter_alt_outlined),
                  label: const Text('Filter by reports'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    side: const BorderSide(color: Colors.black26),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Reports List
            Expanded(
              child: ListView.builder(
                itemCount: _paginatedReports.length,
                itemBuilder: (context, index) {
                  final report = _paginatedReports[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('Date', style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(width: 12),
                            Expanded(child: Text(report['date']!)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        _InfoRow(label: 'Location', value: report['location']!),
                        _InfoRow(label: 'Violation Type', value: report['type']!),
                        _InfoRow(label: 'Status', value: report['status']!),
                        const SizedBox(height: 6),
                        const Text('Actions', style: TextStyle(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 6),
                        Row(
                          children: const [
                            Icon(Icons.remove_red_eye_outlined),
                            SizedBox(width: 12),
                            Icon(Icons.edit_outlined),
                            SizedBox(width: 12),
                            Icon(Icons.delete_outline),
                          ],
                        )
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _PaginationButton(
                    text: 'Previous',
                    onPressed: _goToPreviousBlock,
                  ),
                  const SizedBox(width: 1),
                  ...List.generate(_pagesPerBlock, (i) {
                    int pageNumber = _currentBlockStart + i;
                    if (pageNumber < _totalPages) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: _PaginationButton(
                          text: '${pageNumber + 1}',
                          isActive: _currentPage == pageNumber,
                          onPressed: () => _goToPage(pageNumber),
                        ),
                      );
                    } else {
                      return const SizedBox.shrink();
                    }
                  }),
                  const SizedBox(width: 1),
                  _PaginationButton(
                    text: 'Next',
                    onPressed: _goToNextBlock,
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

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 12),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _PaginationButton extends StatelessWidget {
  final String text;
  final bool isActive;
  final VoidCallback onPressed;

  const _PaginationButton({
    required this.text,
    this.isActive = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: isActive ? Colors.blue.shade900 : Colors.white,
        foregroundColor: isActive ? Colors.white : Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        side: const BorderSide(color: Colors.black26),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      onPressed: onPressed,
      child: Text(text),
    );
  }
}
