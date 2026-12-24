/// Convierte lo que escribe el usuario en la URL base de la instancia, o `null`
/// si no vale. Sin esquema, las direcciones locales usan HTTP y el resto HTTPS.
String? normalizeInstanceUrl(String input) {
  var text = input.trim();
  if (text.isEmpty || text.contains(' ')) return null;

  if (!text.contains('://')) {
    final host = text.split('/').first.split(':').first;
    final isLocal =
        !host.contains('.') ||
        host.endsWith('.local') ||
        RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(host);
    text = '${isLocal ? 'http' : 'https'}://$text';
  }

  final uri = Uri.tryParse(text);
  if (uri == null || uri.host.isEmpty) return null;
  if (uri.scheme != 'http' && uri.scheme != 'https') return null;

  return Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
    path: uri.path.replaceAll(RegExp(r'/+$'), ''),
  ).toString();
}
