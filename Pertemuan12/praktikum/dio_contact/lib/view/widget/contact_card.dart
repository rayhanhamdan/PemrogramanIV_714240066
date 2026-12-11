import 'package:flutter/material.dart';
import '../../model/contact_model.dart';

class ContactCard extends StatelessWidget {
  final ContactResponse ctRes;
  final VoidCallback onDismissed;

  const ContactCard({
    super.key,
    required this.ctRes,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('${ctRes.insertedId ?? ''}_${ctRes.message}_${ctRes.status}'),
      onDismissed: (_) => onDismissed(),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Container(
        padding: const EdgeInsets.all(15),
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.lightBlue[200],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (ctRes.insertedId != null && ctRes.insertedId!.isNotEmpty)
              _buildDataRow('ID', ctRes.insertedId),
            _buildDataRow('Message', ctRes.message),
            _buildDataRow('Status', ctRes.status),
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, dynamic value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 75,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            ': $value',
            softWrap: true,
          ),
        ),
      ],
    );
  }
}