import 'package:flutter/material.dart';

class ClientInfoBanner extends StatelessWidget {
  const ClientInfoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.indigo.shade100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Colors.indigo.shade700),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'La solicitud se registra de inmediato. La validación con la aseguradora se procesa en segundo plano y el estado se actualiza automáticamente.',
            ),
          ),
        ],
      ),
    );
  }
}