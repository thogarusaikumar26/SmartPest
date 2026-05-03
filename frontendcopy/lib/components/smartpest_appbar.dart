import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';

class SmartPestAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const SmartPestAppBar({required this.title});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: [
        IconButton(
          icon: const Icon(Icons.language),
          onPressed: () {
            _showLanguageSelector(context);
          },
        ),
      ],
    );
  }

  void _showLanguageSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text("English"),
              onTap: () {
                context.read<LanguageProvider>().setLocale('en');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text("తెలుగు"),
              onTap: () {
                context.read<LanguageProvider>().setLocale('te');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text("हिन्दी"),
              onTap: () {
                context.read<LanguageProvider>().setLocale('hi');
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}