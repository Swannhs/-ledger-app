import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/ledger_transaction.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/constants.dart';

class TransactionTile extends StatelessWidget {
  final LedgerTransaction transaction;
  final VoidCallback? onDelete;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isGiven = transaction.isGiven;
    final color = isGiven ? AppTheme.given : AppTheme.received;
    final label = isGiven ? Strings.givenLabel : Strings.receivedLabel;
    final icon = isGiven ? Icons.arrow_upward : Icons.arrow_downward;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadow,
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        title: Row(
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                label,
                style: GoogleFonts.notoSansBengali(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              formatDateTimeShort(transaction.date),
              style: GoogleFonts.notoSansBengali(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            if (transaction.note != null) ...[
              const SizedBox(height: 2),
              Text(
                transaction.note!,
                style: GoogleFonts.notoSansBengali(
                  fontSize: 13,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formatTaka(transaction.amount),
              style: GoogleFonts.notoSansBengali(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            if (onDelete != null)
              GestureDetector(
                onTap: onDelete,
                child: const Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: AppTheme.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
