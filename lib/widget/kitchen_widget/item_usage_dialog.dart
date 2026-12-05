import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kussiya/services/pantry_service.dart';
import 'package:kussiya/theme/theme.dart';

class ItemUsageDialog extends StatefulWidget {
  const ItemUsageDialog({
    super.key,
    required this.item,
    required this.onApply,
    required this.onAddToGrocery,
  });

  final KitchenItem item;
  final void Function(double delta) onApply;
  final void Function(String usedQty) onAddToGrocery;

  @override
  State<ItemUsageDialog> createState() => _ItemUsageDialogState();
}

class _ItemUsageDialogState extends State<ItemUsageDialog> {
  bool _isUseMode = true;
  bool _addToGrocery = false;
  final _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  String get _unit {
    final match = RegExp(r'^\d+(?:\.\d+)?\s*(.*)$').firstMatch(widget.item.qty.trim());
    return match?.group(1) ?? '';
  }

  void _submit() {
    final val = double.tryParse(_amountCtrl.text.trim());
    if (val != null && val > 0) {
      widget.onApply(_isUseMode ? -val : val);

      if (_isUseMode && _addToGrocery) {
        final numText = val % 1 == 0 ? val.toInt().toString() : val.toString();
        widget.onAddToGrocery('$numText$_unit');
      }
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.gutterLg,
        AppSpacing.pageMargin,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.gutterLg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.item.name, style: t.titleLarge?.copyWith(color: c.onSurface)),
          Text('Current: ${widget.item.qty}', style: t.bodySmall?.copyWith(color: c.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.gutterMd),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Use')),
              ButtonSegment(value: false, label: Text('Add')),
            ],
            selected: {_isUseMode},
            onSelectionChanged: (s) => setState(() => _isUseMode = s.first),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          TextField(
            controller: _amountCtrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
            decoration: InputDecoration(
              hintText: _isUseMode ? 'Amount used (e.g. 200)' : 'Amount added (e.g. 500)',
            ),
          ),
          if (_isUseMode) ...[
            const SizedBox(height: AppSpacing.gutterXs),
            CheckboxListTile(
              value: _addToGrocery,
              onChanged: (v) => setState(() => _addToGrocery = v ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text('Add to Grocery list', style: t.bodyMedium?.copyWith(color: c.onSurface)),
            ),
          ],
          const SizedBox(height: AppSpacing.gutterMd),
          FilledButton(
            onPressed: _submit,
            child: Text(_isUseMode ? 'Use' : 'Add'),
          ),
        ],
      ),
    );
  }
}