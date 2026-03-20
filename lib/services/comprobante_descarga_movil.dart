import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

Future<void> descargarPdf(List<int> bytes, String nombreArchivo) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/$nombreArchivo');
  await file.writeAsBytes(bytes);
  await OpenFile.open(file.path);
}