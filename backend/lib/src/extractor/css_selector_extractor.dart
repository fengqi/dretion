import 'package:html/parser.dart' as html_parser;

import 'extractor.dart';

class CssSelectorExtractor implements Extractor {
  @override
  String? extract(String rawData, String expression) {
    final document = html_parser.parse(rawData);
    final elements = document.querySelectorAll(expression);
    if (elements.isEmpty) return null;
    return elements.first.text.trim();
  }
}
