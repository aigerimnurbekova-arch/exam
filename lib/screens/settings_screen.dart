import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../services/member_card_service.dart';

/// Dark theme switch and the encrypted member card.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const MemberCardService cardService = MemberCardService();

  final TextEditingController cardController = TextEditingController();
  String? savedCard;

  @override
  void initState() {
    super.initState();
    loadCard();
  }

  @override
  void dispose() {
    cardController.dispose();
    super.dispose();
  }

  Future<void> loadCard() async {
    try {
      final card = await cardService.read();
      if (!mounted) return;
      setState(() {
        savedCard = card;
      });
    } catch (error) {
      showMessage('Secure storage is not available');
    }
  }

  Future<void> saveCard() async {
    final number = cardController.text.trim();
    if (number.length < 4) {
      showMessage('Enter at least 4 digits');
      return;
    }

    try {
      await cardService.save(number);
      if (!mounted) return;
      cardController.clear();
      FocusScope.of(context).unfocus();
      setState(() {
        savedCard = number;
      });
    } catch (error) {
      showMessage('Could not save the card');
    }
  }

  Future<void> deleteCard() async {
    try {
      await cardService.delete();
      if (!mounted) return;
      setState(() {
        savedCard = null;
      });
    } catch (error) {
      showMessage('Could not delete the card');
    }
  }

  void showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final card = savedCard;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Dark theme'),
              value: isDark,
              onChanged: (value) =>
                  context.read<ThemeProvider>().setDark(value),
            ),
            const Divider(height: 32),
            Text('Member card', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            const Text('The number is encrypted in Keychain / KeyStore.'),
            const SizedBox(height: 16),
            if (card != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.lock_outline),
                // Only the last 4 digits are visible.
                title: Text('•••• ${card.substring(card.length - 4)}'),
                trailing: IconButton(
                  onPressed: deleteCard,
                  tooltip: 'Delete card',
                  icon: const Icon(Icons.delete_outline),
                ),
              )
            else ...[
              TextField(
                controller: cardController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(12),
                ],
                decoration: const InputDecoration(hintText: 'Card number'),
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: saveCard, child: const Text('Save card')),
            ],
          ],
        ),
      ),
    );
  }
}
