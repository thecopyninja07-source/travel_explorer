import 'package:flutter/material.dart';

/// The flag picture of a country, with a placeholder when the image fails.
///
/// [heroTag] enables the Hero animation between the grid and the detail screen.
class FlagImage extends StatelessWidget {
  const FlagImage({
    super.key,
    required this.url,
    required this.alpha2,
    this.heroTag,
    this.fit = BoxFit.cover,
  });

  final String url;
  final String alpha2;
  final String? heroTag;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: const Color(0xFFE7E9EE),
      alignment: Alignment.center,
      child: Text(
        alpha2.toUpperCase(),
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
      ),
    );

    final image = url.isEmpty
        ? placeholder
        : Image.network(
            url,
            fit: fit,
            width: double.infinity,
            height: double.infinity,
            // On the web the flag server sends no CORS header, so the browser
            // refuses the image. The fallback loads it with a plain HTML <img>.
            webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
            errorBuilder: (_, _, _) => placeholder,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const ColoredBox(
                color: Color(0xFFF1F2F5),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            },
          );

    // A light border keeps white parts of a flag visible on a white card.
    final bordered = DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0x1A000000)),
      ),
      child: image,
    );

    if (heroTag == null) return bordered;
    return Hero(tag: heroTag!, child: bordered);
  }
}
