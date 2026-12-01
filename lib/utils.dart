import 'package:flutter/services.dart';

String formatGs(dynamic precio) {
  if (precio == null) return 'Gs. 0';
  double valor = (precio is String) ? double.tryParse(precio) ?? 0 : precio.toDouble();
  
  final str = valor.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      );
  return 'Gs. $str';
}

// NUEVO: Función para optimizar imágenes de Cloudinary
String getOptimizedImageUrl(String? url, {int width = 600}) {
  if (url == null || url.isEmpty) return '';
  
  // Si es de Cloudinary, le inyectamos las optimizaciones en la URL
  if (url.contains('cloudinary.com') && url.contains('/upload/')) {
    // q_auto (calidad automática), f_auto (formato webp/avif), w_xxx (ancho)
    return url.replaceFirst('/upload/', '/upload/q_auto,f_auto,w_$width/');
  }
  return url;
}

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  final String separator;
  ThousandsSeparatorInputFormatter({this.separator = '.'});

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue.copyWith(text: '');
    
    final int selectionIndexFromTheRight = newValue.text.length - newValue.selection.end;
    String newText = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    
    if (newText.isEmpty) return newValue.copyWith(text: '');

    final buffer = StringBuffer();
    int count = 0;
    for (int i = newText.length - 1; i >= 0; i--) {
      buffer.write(newText[i]);
      count++;
      if (count == 3 && i != 0) {
        buffer.write(separator);
        count = 0;
      }
    }
    newText = buffer.toString().split('').reversed.join('');
    
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length - selectionIndexFromTheRight),
    );
  }
}