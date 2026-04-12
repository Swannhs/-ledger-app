import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models/ledger_party_type.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';

class ShareSummaryScreen extends StatelessWidget {
  final String partyName;
  final double balance;
  final LedgerPartyType partyType;

  const ShareSummaryScreen({
    super.key,
    required this.partyName,
    required this.balance,
    required this.partyType,
  });

  String get _message {
    final typeLabel =
        partyType == LedgerPartyType.customer ? 'গ্রাহক' : 'সাপ্লায়ার';
    final balanceLine = balance == 0
        ? 'আপনার বর্তমান বাকি শোধ হয়েছে।'
        : balance > 0
            ? 'বর্তমান পাওনা: ${formatTaka(balance)}'
            : 'বর্তমান দেনা: ${formatTaka(balance)}';
    return 'আসসালামু আলাইকুম,\n\n$typeLabel: $partyName\n$balanceLine\n\nহিসাবের খাতা থেকে পাঠানো।';
  }

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: _message));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(Strings.copied)),
      );
    }
  }

  Future<void> _share() async {
    await Share.share(
      _message,
      subject: Strings.transactionSummary,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.shareReminder),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              Strings.transactionSummary,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: SingleChildScrollView(
                    child: Text(
                      _message,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _copy(context),
              icon: const Icon(Icons.copy_outlined),
              label: const Text(Strings.copyMessage),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _share,
              icon: const Icon(Icons.share_outlined),
              label: const Text(Strings.shareNow),
            ),
          ],
        ),
      ),
    );
  }
}
