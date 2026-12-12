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

    if (heroTag == null) return image;
    return Hero(tag: heroTag!, child: image);
  }
}
