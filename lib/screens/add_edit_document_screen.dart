import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../models/document.dart';
import '../services/document_service.dart';

class AddEditDocumentScreen extends StatefulWidget {
  final Document? document;

  const AddEditDocumentScreen({super.key, this.document});

  @override
  State<AddEditDocumentScreen> createState() => _AddEditDocumentScreenState();
}

class _AddEditDocumentScreenState extends State<AddEditDocumentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bordroNoController = TextEditingController();
  final _scNoController = TextEditingController();
  final DocumentService _documentService = DocumentService.instance;

  DocumentType _selectedType = DocumentType.cek;
  File? _onYuzFile;
  File? _arkaYuzFile;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.document != null) {
      _bordroNoController.text = widget.document!.bordroNo;
      _scNoController.text = widget.document!.scNo;
      _selectedType = widget.document!.tip;
    }
  }

  @override
  void dispose() {
    _bordroNoController.dispose();
    _scNoController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source, bool isOnYuz) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        final File imageFile = File(image.path);

        // Dosyayı uygulama dizinine kopyala
        final Directory appDir = await getApplicationDocumentsDirectory();
        final String fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${isOnYuz ? 'on' : 'arka'}.jpg';
        final String filePath = path.join(appDir.path, fileName);
        final File savedFile = await imageFile.copy(filePath);

        setState(() {
          if (isOnYuz) {
            _onYuzFile = savedFile;
          } else {
            _arkaYuzFile = savedFile;
          }
        });
      }
    } catch (e) {
      _showErrorSnackBar('Resim seçilirken hata oluştu: $e');
    }
  }

  Future<void> _saveDocument() async {
    if (!_formKey.currentState!.validate()) return;

    if (_onYuzFile == null && _arkaYuzFile == null) {
      _showErrorSnackBar('En az bir dosya (ön yüz veya arka yüz) seçmelisiniz');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final now = DateTime.now();
      final document = Document(
        id: widget.document?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        bordroNo: _bordroNoController.text.trim(),
        scNo: _scNoController.text.trim(),
        tip: _selectedType,
        onYuzPath: _onYuzFile?.path,
        arkaYuzPath: _arkaYuzFile?.path,
        createdAt: widget.document?.createdAt ?? now,
        updatedAt: now,
      );

      await _documentService.saveDocument(document);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.document == null
                ? 'Belge başarıyla eklendi'
                : 'Belge başarıyla güncellendi'),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      _showErrorSnackBar('Belge kaydedilirken hata oluştu: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Widget _buildImagePicker(String title, File? file, bool isOnYuz) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (file != null) ...[
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    file,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera, isOnYuz),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Kamera'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery, isOnYuz),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galeri'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        if (isOnYuz) {
                          _onYuzFile = null;
                        } else {
                          _arkaYuzFile = null;
                        }
                      });
                    },
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              ),
            ] else ...[
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.grey.shade300,
                    style: BorderStyle.solid,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: InkWell(
                  onTap: () => _pickImage(ImageSource.gallery, isOnYuz),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Resim eklemek için tıklayın',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera, isOnYuz),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Kamera'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery, isOnYuz),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Galeri'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.document == null ? 'Yeni Belge' : 'Belge Düzenle'),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: _saveDocument,
              child: const Text(
                'Kaydet',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Belge türü seçimi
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
                      Row(
                        children: DocumentType.values.map((type) {
                          return Expanded(
                            child: RadioListTile<DocumentType>(
                              title: Text(type.displayName),
                              value: type,
                              groupValue: _selectedType,
                              onChanged: (value) {
                                setState(() {
                                  _selectedType = value!;
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Bordro No
              TextFormField(
                controller: _bordroNoController,
                decoration: const InputDecoration(
                  labelText: 'Bordro No *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.receipt),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Bordro No zorunludur';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // SC No
              TextFormField(
                controller: _scNoController,
                decoration: const InputDecoration(
                  labelText: 'SC No *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.confirmation_number),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'SC No zorunludur';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Ön yüz resmi
              _buildImagePicker('Ön Yüz Resmi', _onYuzFile, true),

              const SizedBox(height: 16),

              // Arka yüz resmi
              _buildImagePicker('Arka Yüz Resmi', _arkaYuzFile, false),

              const SizedBox(height: 24),

              // Kaydet butonu
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveDocument,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(widget.document == null
                          ? 'Belge Ekle'
                          : 'Belge Güncelle'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
