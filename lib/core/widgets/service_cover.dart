import 'package:flutter/material.dart';

import '../data/demo_store.dart';
import '../network/api_client.dart';

class ServiceCover extends StatelessWidget {
  final String category;
  final String image;

  const ServiceCover({super.key, required this.category, required this.image});

  static bool isCustom(String image) =>
      image.isNotEmpty && !gambarKategori.containsValue(image);

  /// Shows the uploaded cover. Services without one use a bundled image of
  /// their category, so the cover is never empty.
  @override
  Widget build(BuildContext context) {
    final kategori = gambarKategori.containsKey(category) ? category : 'desain';
    final bawaan = Image.asset(
      'assets/kategori/$kategori.webp',
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
    );
    final uri = Uri.tryParse(image);
    final url = uri == null
        ? null
        : Uri.parse(ApiClient.instance.baseUrl).resolveUri(uri);
    if (!isCustom(image) ||
        url == null ||
        (url.scheme != 'https' &&
            (url.scheme != 'http' ||
                url.origin != Uri.parse(ApiClient.instance.baseUrl).origin))) {
      return bawaan;
    }
    return Image.network(
      url.toString(),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stack) => bawaan,
    );
  }
}
