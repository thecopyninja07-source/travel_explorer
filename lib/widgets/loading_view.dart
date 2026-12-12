import 'package:flutter/material.dart';

/// Shown while data is being fetched.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message = 'Loading countries...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
