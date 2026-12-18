import 'package:flutter/material.dart';
import '../models/calculation_history_item.dart';

class HistorySheet extends StatelessWidget {
  final List<CalculationHistoryItem> items;
  final bool isDarkMode;
  final ValueChanged<CalculationHistoryItem> onSelect;
  final VoidCallback onClear;

  const HistorySheet({
    super.key,
    required this.items,
    required this.isDarkMode,
    required this.onSelect,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isDarkMode ? const Color(0xFF1A1C22) : const Color(0xFFFFFFFF);
    final primaryColor =
        isDarkMode ? const Color(0xFFF5F6F8) : const Color(0xFF14161A);
    final secondaryColor =
        isDarkMode ? const Color(0xFF8E929B) : const Color(0xFF666B75);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.65,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: secondaryColor.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'History',
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (items.isNotEmpty)
                TextButton.icon(
                  onPressed: () {
                    onClear();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.delete_outline,
                      color: Color(0xFFFF9F43), size: 18),
                  label: const Text(
                    'Clear',
                    style: TextStyle(color: Color(0xFFFF9F43)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(
                'No calculations yet',
                style: TextStyle(color: secondaryColor, fontSize: 15),
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: items.length,
                separatorBuilder: (_, __) => Divider(
                  color: secondaryColor.withValues(alpha: 0.15),
                  height: 1,
                ),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    onTap: () {
                      onSelect(item);
                      Navigator.of(context).pop();
                    },
                    title: Text(
                      item.expression,
                      textAlign: TextAlign.right,
                      style: TextStyle(color: secondaryColor, fontSize: 15),
                    ),
                    subtitle: Text(
                      '= ${item.result}',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
