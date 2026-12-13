import 'package:flutter/material.dart';
import 'package:universal_glass/glass.dart';

class PaymentFormContent extends StatefulWidget {
  const PaymentFormContent({super.key});

  @override
  State<PaymentFormContent> createState() => _PaymentFormContentState();
}

class _PaymentFormContentState extends State<PaymentFormContent> {
  String _cardType = 'Credit Card';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GlassText('Payment Information', fontSize: 16, fontWeight: FontWeight.w600),
        const SizedBox(height: 16),
        GlassResponsiveGrid(
          mobileColumns: 1,
          tabletColumns: 2,
          spacing: 16,
          runSpacing: 16,
          children: [
            DropdownButtonFormField<String>(
              value: _cardType,
              decoration: const InputDecoration(labelText: 'Card Type'),
              items: const [
                DropdownMenuItem(value: 'Credit Card', child: Text('Credit Card')),
                DropdownMenuItem(value: 'Paypal', child: Text('Paypal')),
                DropdownMenuItem(value: 'Bank Transfer', child: Text('Bank Transfer')),
              ],
              onChanged: (v) => setState(() => _cardType = v!),
            ),
            TextField(
              decoration: InputDecoration(
                labelText: 'Card Holder Name',
                hintText: 'Card Holder Name',
              ),
            ),
            TextField(
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Card Number',
                hintText: 'Card Number',
              ),
            ),
            TextField(
              decoration: InputDecoration(
                labelText: 'CVC',
                hintText: 'CVC',
              ),
            ),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Expiration (Month)'),
              items: List.generate(12, (i) => DropdownMenuItem(value: '${i+1}', child: Text('${i+1}'))),
              onChanged: (_) {},
            ),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Expiration (Year)'),
              items: List.generate(10, (i) => DropdownMenuItem(value: '${2026+i}', child: Text('${2026+i}'))),
              onChanged: (_) {},
            ),
          ],
        ),
      ],
    );
  }
}