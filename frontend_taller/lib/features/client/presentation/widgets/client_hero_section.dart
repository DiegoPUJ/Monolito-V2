import 'package:flutter/material.dart';

class ClientHeroSection extends StatelessWidget {
  const ClientHeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sistema de Asistencias Vehiculares 24/7',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo.shade900,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Registra una solicitud de asistencia y realiza seguimiento del proceso en tiempo real.',
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}