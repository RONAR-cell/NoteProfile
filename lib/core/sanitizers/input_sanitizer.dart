/// Centralized input sanitization to prevent malicious payload storage.
class InputSanitizer {
  InputSanitizer._();

  static final _controlChars = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]');
  static final _excessiveWhitespace = RegExp(r'\s{2,}');
  static final _scriptTag = RegExp(
    r'<\s*script\b[^>]*>.*?<\s*/\s*script\s*>',
    caseSensitive: false,
    dotAll: true,
  );
  static final _htmlTag = RegExp(r'<[^>]+>', caseSensitive: false);
  static final _javascriptProtocol = RegExp(
    r'javascript\s*:',
    caseSensitive: false,
  );
  static final _onEventHandler = RegExp(
    r'\bon\w+\s*=',
    caseSensitive: false,
  );

  static String sanitize(String input) {
    var result = input.replaceAll(_controlChars, '');
    result = result.trim();
    result = result.replaceAll(_scriptTag, '');
    result = result.replaceAll(_htmlTag, '');
    result = result.replaceAll(_javascriptProtocol, '');
    result = result.replaceAll(_onEventHandler, '');
    result = result.replaceAll(_excessiveWhitespace, ' ');
    return result.trim();
  }

  static String sanitizeEmail(String email) {
    return sanitize(email).toLowerCase();
  }

  static String sanitizeMultiline(String input) {
    var result = input.replaceAll(_controlChars, '');
    result = result.replaceAll(_scriptTag, '');
    result = result.replaceAll(_htmlTag, '');
    result = result.replaceAll(_javascriptProtocol, '');
    result = result.replaceAll(_onEventHandler, '');
    final lines = result.split('\n');
    final sanitizedLines = lines.map((line) {
      final trimmed = line.trim().replaceAll(_excessiveWhitespace, ' ');
      return trimmed;
    }).toList();
    return sanitizedLines.join('\n').trim();
  }

  static bool containsMaliciousPayload(String input) {
    return _scriptTag.hasMatch(input) ||
        _javascriptProtocol.hasMatch(input) ||
        _onEventHandler.hasMatch(input);
  }
}
