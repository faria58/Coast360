import 'dart:io';

import 'package:bd_nid_ocr/bd_nid_ocr.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;

import '../../domain/entities/nid_ocr_data.dart';
import '../../domain/services/nid_ocr_service.dart';

/// On-device Bangladesh NID OCR using Google ML Kit + `bd_nid_ocr`'s
/// [NidScanParser] (normalization, regex extraction, MRZ, and PDF417 decoding).
///
/// Recognizers are created lazily on first scan and invoked sequentially so
/// single-sided captures (front-only or back-only) never pass a dummy image
/// below ML Kit's 32x32 minimum dimension and never contend on native pipes.
@Injectable(as: NidOcrService)
class BdNidOcrService implements NidOcrService {
  BdNidOcrService({NidScanParser parser = const NidScanParser()})
    : _parser = parser;

  final NidScanParser _parser;

  TextRecognizer? _latinRecognizer;
  TextRecognizer? _devanagariRecognizer;
  BarcodeScanner? _barcodeScanner;

  static bool isSupportedImagePath(String path) {
    final ext = p.extension(path).toLowerCase();
    return const {'.jpg', '.jpeg', '.png', '.webp', '.bmp'}.contains(ext);
  }

  Future<String> _recognizeText(File image) async {
    final inputImage = InputImage.fromFile(image);
    final latin = _latinRecognizer ??= TextRecognizer(
      script: TextRecognitionScript.latin,
    );
    final latinResult = await latin.processImage(inputImage);

    // Devanagari is used by bd_nid_ocr as a Bengali proxy; keep Latin working
    // even if a handset lacks the optional Devanagari model at runtime.
    var devanagariText = '';
    try {
      final devanagari = _devanagariRecognizer ??= TextRecognizer(
        script: TextRecognitionScript.devanagiri,
      );
      final devResult = await devanagari.processImage(inputImage);
      devanagariText = devResult.text;
    } catch (e) {
      debugPrint('Devanagari OCR skipped: $e');
    }

    return devanagariText.isEmpty
        ? latinResult.text
        : '$devanagariText\n${latinResult.text}';
  }

  Future<String?> _scanBarcode(File image) async {
    try {
      final scanner = _barcodeScanner ??= BarcodeScanner(
        formats: [BarcodeFormat.pdf417],
      );
      final barcodes = await scanner.processImage(InputImage.fromFile(image));
      if (barcodes.isNotEmpty) return barcodes.first.rawValue;
    } catch (e) {
      debugPrint('NID barcode scan skipped: $e');
    }
    return null;
  }

  @override
  Future<NidOcrData> scan({File? frontImage, File? backImage}) async {
    final validFront =
        frontImage != null && isSupportedImagePath(frontImage.path)
            ? frontImage
            : null;
    final validBack =
        backImage != null && isSupportedImagePath(backImage.path)
            ? backImage
            : null;

    if (validFront == null && validBack == null) {
      return NidOcrData.empty;
    }

    final frontText =
        validFront != null ? await _recognizeText(validFront) : '';
    final backText = validBack != null ? await _recognizeText(validBack) : '';
    final barcodeRaw = validBack != null ? await _scanBarcode(validBack) : null;

    final card = _parser.parse(frontText: frontText, backText: backText);
    final barcodeData = barcodeRaw != null
        ? _parser.parseBarcode(barcodeRaw)
        : const <String, dynamic>{};

    return NidOcrMapper.fromScanResult(
      NidScanResult(card: card, barcodeData: barcodeData),
    );
  }

  @override
  Future<void> dispose() async {
    final latin = _latinRecognizer;
    final devanagari = _devanagariRecognizer;
    final barcode = _barcodeScanner;
    _latinRecognizer = null;
    _devanagariRecognizer = null;
    _barcodeScanner = null;

    if (latin != null) await latin.close();
    if (devanagari != null) await devanagari.close();
    if (barcode != null) await barcode.close();
  }
}
