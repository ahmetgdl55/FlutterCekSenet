import 'package:flutter/material.dart';
import '../models/document.dart';

class FilterScreen extends StatefulWidget {
  final DocumentType? currentType;
  final String? currentSearch;

  const FilterScreen({
    super.key,
    this.currentType,
    this.currentSearch,
  });

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  DocumentType? _selectedType;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedType = widget.currentType;
    _searchController.text = widget.currentSearch ?? '';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    Navigator.of(context).pop({
      'type': _selectedType,
      'search': _searchController.text.trim(),
    });
  }

  void _clearFilters() {
    setState(() {
      _selectedType = null;
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filtreler'),
        actions: [
          TextButton(
            onPressed: _clearFilters,
            child: const Text(
              'Temizle',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Arama
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Arama',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Bordro No veya SC No ile ara...',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Belge türü filtresi
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Belge Türü',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...DocumentType.values.map((type) {
                      return RadioListTile<DocumentType>(
                        title: Row(
                          children: [
                            Icon(
                              type == DocumentType.cek
                                  ? Icons.account_balance_wallet
                                  : Icons.description,
                              color: type == DocumentType.cek
                                  ? Colors.green.shade700
                                  : Colors.orange.shade700,
                            ),
                            const SizedBox(width: 8),
                            Text(type.displayName),
                          ],
                        ),
                        value: type,
                        groupValue: _selectedType,
                        onChanged: (value) {
                          setState(() {
                            _selectedType = value;
                          });
                        },
                      );
                    }).toList(),

                    // Tümü seçeneği
                    RadioListTile<DocumentType?>(
                      title: const Row(
                        children: [
                          Icon(Icons.list, color: Colors.blue),
                          SizedBox(width: 8),
                          Text('Tümü'),
                        ],
                      ),
                      value: null,
                      groupValue: _selectedType,
                      onChanged: (value) {
                        setState(() {
                          _selectedType = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            // Uygula butonu
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _applyFilters,
                child: const Text('Filtreleri Uygula'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
