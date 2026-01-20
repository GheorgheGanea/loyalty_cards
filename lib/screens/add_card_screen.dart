import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import 'package:barcode_widget/barcode_widget.dart' as bw;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../models/loyalty_card.dart';
import '../providers/cards_provider.dart';
import 'scan_card_screen.dart';

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _valueController = TextEditingController();
  final _barcodeKey = GlobalKey();
  final _imagePicker = ImagePicker();
  CardType _selectedType = CardType.barcode;
  bool _isSaving = false;
  bool _isScanning = false;
  String? _importedImagePath;

  @override
  void dispose() {
    _nameController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  Future<String?> _captureBarcode() async {
    try {
      await Future.delayed(const Duration(milliseconds: 100));
      final boundary =
          _barcodeKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return null;

      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final directory = await getApplicationDocumentsDirectory();
      final fileName = '${const Uuid().v4()}.png';
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      return file.path;
    } catch (e) {
      debugPrint('Error capturing barcode: $e');
      return null;
    }
  }

  Future<void> _scanFromImage(ImageSource source) async {
    if (_isScanning) return;

    try {
      final pickedFile = await _imagePicker.pickImage(source: source);
      if (pickedFile == null) return;

      setState(() => _isScanning = true);

      final controller = MobileScannerController();
      final result = await controller.analyzeImage(pickedFile.path);
      await controller.dispose();

      if (!mounted) return;

      if (result != null && result.barcodes.isNotEmpty) {
        final barcode = result.barcodes.first;
        if (barcode.rawValue != null) {
          // Save the imported image as thumbnail
          final directory = await getApplicationDocumentsDirectory();
          final fileName = '${const Uuid().v4()}.png';
          final savedPath = '${directory.path}/$fileName';
          await File(pickedFile.path).copy(savedPath);

          // Try to extract text for card name
          String? detectedName = await _extractCardName(pickedFile.path);

          setState(() {
            _valueController.text = barcode.rawValue!;
            _importedImagePath = savedPath;
            if (detectedName != null && _nameController.text.isEmpty) {
              _nameController.text = detectedName;
            }
            // Auto-detect QR code vs barcode
            if (barcode.format == BarcodeFormat.qrCode) {
              _selectedType = CardType.qrcode;
            } else {
              _selectedType = CardType.barcode;
            }
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                detectedName != null
                    ? 'Code and name detected!'
                    : 'Code detected successfully!',
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No barcode or QR code found in image'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error scanning image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to scan image'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isScanning = false);
      }
    }
  }

  Future<String?> _extractCardName(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final textRecognizer = TextRecognizer();
      final recognizedText = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();

      if (recognizedText.text.isEmpty) return null;

      // Common loyalty card brand names to look for
      final commonBrands = [
        'starbucks',
        'target',
        'walmart',
        'costco',
        'cvs',
        'walgreens',
        'kroger',
        'safeway',
        'whole foods',
        'trader joe',
        'aldi',
        'best buy',
        'home depot',
        'lowes',
        'ikea',
        'nordstrom',
        'macy',
        'kohls',
        'jcpenney',
        'sephora',
        'ulta',
        'bath & body',
        'victoria',
        'gap',
        'old navy',
        'banana republic',
        'h&m',
        'zara',
        'nike',
        'adidas',
        'puma',
        'under armour',
        'foot locker',
        'petco',
        'petsmart',
        'chewy',
        'panera',
        'chipotle',
        'subway',
        'dunkin',
        'mcdonald',
        'burger king',
        'wendy',
        'chick-fil-a',
        'amazon',
        'ebay',
        'etsy',
        'paypal',
        'apple',
        'google',
        'lidl',
        'auchan',
        'carrefour',
        'tesco',
        'sainsbury',
        'asda',
        'mega image',
        'kaufland',
        'penny',
        'profi',
        'cora',
        'metro',
      ];

      // Get all text blocks and find potential card names
      final lines = recognizedText.blocks
          .expand((block) => block.lines)
          .map((line) => line.text.trim())
          .where((text) => text.length >= 3 && text.length <= 30)
          .toList();

      // First, try to find a known brand
      for (final line in lines) {
        final lowerLine = line.toLowerCase();
        for (final brand in commonBrands) {
          if (lowerLine.contains(brand)) {
            return _capitalizeWords(line);
          }
        }
      }

      // If no known brand, return the first significant text that's not a number
      for (final line in lines) {
        if (RegExp(r'^\d+$').hasMatch(line.replaceAll(RegExp(r'[\s\-]'), ''))) {
          continue;
        }
        if (line.length >= 3 && RegExp(r'^[a-zA-Z\s&\-\.]+$').hasMatch(line)) {
          return _capitalizeWords(line);
        }
      }

      return null;
    } catch (e) {
      debugPrint('Error extracting text: $e');
      return null;
    }
  }

  String _capitalizeWords(String text) {
    return text
        .split(' ')
        .map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        })
        .join(' ');
  }

  void _showImageSourcePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text(
                  'Import from Image',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.photo_library, color: Colors.white),
                ),
                title: const Text('Choose from Gallery'),
                subtitle: const Text('Select a screenshot or photo'),
                onTap: () {
                  Navigator.pop(context);
                  _scanFromImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.green,
                  child: Icon(Icons.camera_alt, color: Colors.white),
                ),
                title: const Text('Take Photo'),
                subtitle: const Text('Capture a barcode or QR code'),
                onTap: () {
                  Navigator.pop(context);
                  _scanFromImage(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveCard() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSaving) return;

    setState(() => _isSaving = true);

    // Use imported image if available, otherwise capture the barcode preview
    final thumbnailPath = _importedImagePath ?? await _captureBarcode();
    final card = LoyaltyCard(
      id: const Uuid().v4(),
      name: _nameController.text.trim(),
      value: _valueController.text.trim(),
      type: _selectedType,
      thumbnailPath: thumbnailPath,
      createdAt: DateTime.now(),
    );

    if (!mounted) return;
    await context.read<CardsProvider>().addCard(card);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Add Card'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Card Name',
                          hintText: 'e.g., Starbucks, Target',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value?.trim().isEmpty ?? true
                            ? 'Please enter a card name'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _valueController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Card Number/Code',
                          hintText: 'Enter or scan the code',
                          border: const OutlineInputBorder(),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.image),
                                tooltip: 'Import from image',
                                onPressed: _isScanning
                                    ? null
                                    : _showImageSourcePicker,
                              ),
                              IconButton(
                                icon: const Icon(Icons.qr_code_scanner),
                                tooltip: 'Scan with camera',
                                onPressed: () async {
                                  final result = await Navigator.push<String>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const ScanCardScreen(),
                                    ),
                                  );
                                  if (result != null) {
                                    setState(() {
                                      _valueController.text = result;
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        validator: (value) => value?.trim().isEmpty ?? true
                            ? 'Please enter the card code'
                            : null,
                      ),
                      if (_isScanning) ...[
                        const SizedBox(height: 16),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 8),
                            Text('Scanning image...'),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      SegmentedButton<CardType>(
                        segments: const [
                          ButtonSegment(
                            value: CardType.barcode,
                            label: Text('Barcode'),
                            icon: Icon(Icons.view_week),
                          ),
                          ButtonSegment(
                            value: CardType.qrcode,
                            label: Text('QR Code'),
                            icon: Icon(Icons.qr_code),
                          ),
                        ],
                        selected: {_selectedType},
                        onSelectionChanged: (selected) {
                          setState(() => _selectedType = selected.first);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_valueController.text.isNotEmpty) ...[
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        const Text(
                          'Preview',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),
                        RepaintBoundary(
                          key: _barcodeKey,
                          child: Container(
                            color: Colors.white,
                            padding: const EdgeInsets.all(8),
                            child: _selectedType == CardType.qrcode
                                ? bw.BarcodeWidget(
                                    barcode: bw.Barcode.qrCode(),
                                    data: _valueController.text,
                                    width: 150,
                                    height: 150,
                                  )
                                : bw.BarcodeWidget(
                                    barcode: bw.Barcode.code128(),
                                    data: _valueController.text,
                                    width: 200,
                                    height: 80,
                                    drawText: false,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              ElevatedButton(
                onPressed: _isSaving ? null : _saveCard,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save Card', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
