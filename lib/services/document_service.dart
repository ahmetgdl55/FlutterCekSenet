import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/document.dart';

class DocumentService {
  static const String _documentsKey = 'documents';
  static DocumentService? _instance;
  static DocumentService get instance => _instance ??= DocumentService._();

  DocumentService._();

  Future<List<Document>> getAllDocuments() async {
    final prefs = await SharedPreferences.getInstance();
    final documentsJson = prefs.getStringList(_documentsKey) ?? [];

    return documentsJson
        .map((json) => Document.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<Document?> getDocumentById(String id) async {
    final documents = await getAllDocuments();
    try {
      return documents.firstWhere((doc) => doc.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<List<Document>> getDocuments({
    String? bordroNo,
    String? scNo,
    DocumentType? tip,
  }) async {
    var documents = await getAllDocuments();

    if (bordroNo != null && bordroNo.isNotEmpty) {
      documents = documents
          .where((doc) =>
              doc.bordroNo.toLowerCase().contains(bordroNo.toLowerCase()))
          .toList();
    }

    if (scNo != null && scNo.isNotEmpty) {
      documents = documents
          .where((doc) => doc.scNo.toLowerCase().contains(scNo.toLowerCase()))
          .toList();
    }

    if (tip != null) {
      documents = documents.where((doc) => doc.tip == tip).toList();
    }

    return documents;
  }

  Future<String> saveDocument(Document document) async {
    final prefs = await SharedPreferences.getInstance();
    final documents = await getAllDocuments();

    final existingIndex = documents.indexWhere((doc) => doc.id == document.id);

    if (existingIndex >= 0) {
      documents[existingIndex] = document;
    } else {
      documents.add(document);
    }

    final documentsJson =
        documents.map((doc) => jsonEncode(doc.toJson())).toList();
    await prefs.setStringList(_documentsKey, documentsJson);

    return document.id;
  }

  Future<bool> deleteDocument(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final documents = await getAllDocuments();

    documents.removeWhere((doc) => doc.id == id);

    final documentsJson =
        documents.map((doc) => jsonEncode(doc.toJson())).toList();
    await prefs.setStringList(_documentsKey, documentsJson);

    return true;
  }

  Future<List<String>> getFileList() async {
    final documents = await getAllDocuments();
    final files = <String>[];

    for (final doc in documents) {
      if (doc.onYuzPath != null) files.add(doc.onYuzPath!);
      if (doc.arkaYuzPath != null) files.add(doc.arkaYuzPath!);
    }

    return files;
  }

  Future<Map<String, dynamic>> getDataStatus() async {
    final documents = await getAllDocuments();
    final files = await getFileList();

    return {
      'totalDocuments': documents.length,
      'totalFiles': files.length,
      'cekCount': documents.where((doc) => doc.tip == DocumentType.cek).length,
      'senetCount':
          documents.where((doc) => doc.tip == DocumentType.senet).length,
      'hasDatabaseConnection': false, // Local storage kullandığımız için false
      'storageType': 'Local Storage',
    };
  }
}
