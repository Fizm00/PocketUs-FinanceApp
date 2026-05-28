import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ReportExporter {
  /// Captures the widget wrapped in a [RepaintBoundary] using its [GlobalKey].
  /// Renders as high-definition image (pixel ratio: 3.0), writes it to a temp file,
  /// and initiates system share dialog.
  static Future<bool> exportWidgetToImage({
    required GlobalKey boundaryKey,
    required String fileNamePrefix,
  }) async {
    try {
      final boundary = boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        debugPrint("Error: RenderRepaintBoundary not found for the provided GlobalKey.");
        return false;
      }

      // Check if the repaint boundary is currently active/drawing
      // (sometimes required if it has not laid out yet)
      if (boundary.debugNeedsPaint) {
        await Future.delayed(const Duration(milliseconds: 100));
      }

      // Capture the widget rendering as ui.Image with 3.0 pixel ratio for crisp high-definition output
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        debugPrint("Error: Could not obtain image byte data.");
        return false;
      }

      final pngBytes = byteData.buffer.asUint8List();

      // Get temp directory to store file
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/${fileNamePrefix}_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(pngBytes);

      // Invoke sharing sheet
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Berikut adalah laporan keuangan bulanan saya yang diunduh secara offline & aman dari PocketUs.',
      );
      return true;
    } catch (e) {
      debugPrint("Gagal mengekspor laporan: $e");
      return false;
    }
  }
}
