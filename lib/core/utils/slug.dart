/// URL-style name: lowercase, runs of anything but a–z/0–9 become one dash.
/// "Front Desk!" → "front-desk".
String slugify(String value) => value
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');
