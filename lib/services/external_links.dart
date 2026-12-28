class ExternalLinks {
  const ExternalLinks._();

  static Uri? whatsappUri(String phoneNumber) {
    final digits = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return null;

    final normalized = digits.startsWith('0')
        ? '62${digits.substring(1)}'
        : digits.startsWith('62')
            ? digits
            : '';
    if (!RegExp(r'^62\d{8,13}$').hasMatch(normalized)) return null;

    return Uri.https('wa.me', '/$normalized');
  }

  static Uri? googleMapsUri(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        uri.scheme != 'https' ||
        !{'maps.google.com', 'www.google.com'}.contains(uri.host) ||
        !uri.path.startsWith('/maps')) {
      return null;
    }
    return uri;
  }
}
