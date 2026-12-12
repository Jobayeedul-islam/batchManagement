import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/db.dart';

const _months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

class PaymentGrid extends StatefulWidget {
  final Student student;
  final bool editable;
  const PaymentGrid({super.key, required this.student, required this.editable});
  @override
  State<PaymentGrid> createState() => _PaymentGridState();
}

class _PaymentGridState extends State<PaymentGrid> {
  int _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final paid = widget.student.paidMonths.toSet();
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => setState(() => _year--)),
        Text('$_year', style: Theme.of(context).textTheme.titleLarge),
        IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => setState(() => _year++)),
      ]),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: List.generate(12, (i) {
          final key = '$_year-${(i + 1).toString().padLeft(2, '0')}';
          final isPaid = paid.contains(key);
          return FilterChip(
            label: Text(_months[i]),
            selected: isPaid,
            showCheckmark: true,
            onSelected: widget.editable
                ? (v) => Db.setPaid(widget.student.uid, key, v)
                : null,
          );
        }),
      ),
      const SizedBox(height: 8),
      Text('${paid.where((m) => m.startsWith('$_year')).length} of 12 months paid in $_year'),
    ]);
  }
}
