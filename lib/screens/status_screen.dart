import 'package:flutter/material.dart';
import '../services/document_service.dart';

class StatusScreen extends StatefulWidget {
  const StatusScreen({super.key});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  final DocumentService _documentService = DocumentService.instance;
  Map<String, dynamic>? _statusData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final status = await _documentService.getDataStatus();
      setState(() {
        _statusData = status;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Durum bilgileri yüklenirken hata oluştu: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistem Durumu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadStatus,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _statusData == null
              ? const Center(
                  child: Text('Durum bilgileri yüklenemedi'),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Genel durum kartı
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.storage,
                                    color: Colors.blue.shade700,
                                    size: 32,
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'Veri Saklama Durumu',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _buildStatusRow(
                                'Saklama Türü',
                                _statusData!['storageType'],
                                Icons.folder,
                              ),
                              _buildStatusRow(
                                'Veritabanı Bağlantısı',
                                _statusData!['hasDatabaseConnection']
                                    ? 'Aktif'
                                    : 'Pasif',
                                _statusData!['hasDatabaseConnection']
                                    ? Icons.check_circle
                                    : Icons.cancel,
                                _statusData!['hasDatabaseConnection']
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Belge istatistikleri
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.description,
                                    color: Colors.green.shade700,
                                    size: 32,
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'Belge İstatistikleri',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _buildStatusRow(
                                'Toplam Belge',
                                '${_statusData!['totalDocuments']}',
                                Icons.inventory,
                              ),
                              _buildStatusRow(
                                'Çek Sayısı',
                                '${_statusData!['cekCount']}',
                                Icons.account_balance_wallet,
                                Colors.green,
                              ),
                              _buildStatusRow(
                                'Senet Sayısı',
                                '${_statusData!['senetCount']}',
                                Icons.description,
                                Colors.orange,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Dosya istatistikleri
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.folder,
                                    color: Colors.purple.shade700,
                                    size: 32,
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'Dosya İstatistikleri',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _buildStatusRow(
                                'Toplam Dosya',
                                '${_statusData!['totalFiles']}',
                                Icons.attach_file,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Yenile butonu
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _loadStatus,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Durumu Yenile'),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildStatusRow(
    String label,
    String value,
    IconData icon, [
    Color? iconColor,
  ]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(
            icon,
            color: iconColor ?? Colors.grey.shade600,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: iconColor ?? Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
