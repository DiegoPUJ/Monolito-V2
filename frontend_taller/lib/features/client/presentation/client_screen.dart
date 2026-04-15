import 'package:flutter/material.dart';

import '../../../models/assistance_request.dart';
import '../../../models/provider.dart';
import '../application/client_request_controller.dart';
import 'widgets/client_hero_section.dart';
import 'widgets/client_info_banner.dart';
import 'widgets/client_section_card.dart';

class AssistanceScreen extends StatefulWidget {
  const AssistanceScreen({super.key});

  @override
  State<AssistanceScreen> createState() => _AssistanceScreenState();
}

class _AssistanceScreenState extends State<AssistanceScreen> {
  final ClientRequestController _controller = ClientRequestController();

  final TextEditingController _clientNameController = TextEditingController();
  final TextEditingController _vehiclePlateController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  AssistanceRequest? _currentRequest;

  bool _isLoading = false;
  bool _loadingProviders = true;

  List<ProviderModel> _providers = [];
  int? _selectedProviderId;

  @override
  void initState() {
    super.initState();
    _loadProviders();
    _restoreLastRequest();
  }

  Future<void> _loadProviders() async {
    try {
      final providers = await _controller.loadProviders();

      setState(() {
        _providers = providers;
        if (providers.isNotEmpty) {
          _selectedProviderId = providers.first.id;
        }
        _loadingProviders = false;
      });
    } catch (e) {
      setState(() {
        _loadingProviders = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar aseguradoras: $e')),
      );
    }
  }

  Future<void> _restoreLastRequest() async {
    final restored = await _controller.restoreLastRequest(
      onUpdated: (result) {
        if (!mounted) return;
        setState(() {
          _currentRequest = result;
          _isLoading = result.status != 'completed';
        });
      },
    );

    if (restored != null && mounted) {
      setState(() {
        _currentRequest = restored;
        _isLoading = restored.status != 'completed';
      });
    }
  }

  Future<void> _createRequest() async {
    final clientName = _clientNameController.text.trim();
    final vehiclePlate = _vehiclePlateController.text.trim();
    final location = _locationController.text.trim();
    final description = _descriptionController.text.trim();

    if (clientName.isEmpty ||
        vehiclePlate.isEmpty ||
        location.isEmpty ||
        description.isEmpty ||
        _selectedProviderId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor completa todos los campos.'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _currentRequest = null;
    });

    try {
      final requestId = await _controller.createRequest(
        clientName: clientName,
        vehiclePlate: vehiclePlate,
        location: location,
        description: description,
        providerId: _selectedProviderId!,
      );

      _clientNameController.clear();
      _vehiclePlateController.clear();
      _locationController.clear();
      _descriptionController.clear();

      _controller.startPolling(
        requestId: requestId,
        onUpdated: (result) {
          if (!mounted) return;
          setState(() {
            _currentRequest = result;
            _isLoading = result.status != 'completed';
          });
        },
        onCompleted: () {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('La solicitud fue completada exitosamente.'),
            ),
          );
        },
        onError: () {
          if (!mounted) return;
          setState(() {
            _isLoading = false;
          });
        },
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Solicitud enviada correctamente.'),
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al enviar solicitud: $e')),
      );
    }
  }

  @override
  void dispose() {
    _controller.stopPolling();
    _clientNameController.dispose();
    _vehiclePlateController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Pendiente';
      case 'processing':
        return 'En proceso';
      case 'completed':
        return 'Completada';
      default:
        return status;
    }
  }

  Color _statusBgColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange.shade100;
      case 'processing':
        return Colors.blue.shade100;
      case 'completed':
        return Colors.green.shade100;
      default:
        return Colors.grey.shade300;
    }
  }

  Color _statusTextColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange.shade900;
      case 'processing':
        return Colors.blue.shade900;
      case 'completed':
        return Colors.green.shade900;
      default:
        return Colors.black87;
    }
  }

  String _providerNameById(int? providerId) {
    if (providerId == null) return 'No disponible';

    for (final provider in _providers) {
      if (provider.id == providerId) {
        return provider.name;
      }
    }

    return _currentRequest?.providerName ?? 'No disponible';
  }

  Widget _buildFormCard() {
    return ClientSectionCard(
      title: 'Registrar solicitud',
      icon: Icons.assignment_outlined,
      child: Column(
        children: [
          TextField(
            controller: _clientNameController,
            decoration: const InputDecoration(
              labelText: 'Nombre del cliente',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _vehiclePlateController,
            decoration: const InputDecoration(
              labelText: 'Placa del vehículo',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.directions_car_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _locationController,
            decoration: const InputDecoration(
              labelText: 'Ubicación',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Descripción del incidente',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.description_outlined),
            ),
          ),
          const SizedBox(height: 12),
          if (_loadingProviders)
            const LinearProgressIndicator()
          else ...[
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Aseguradora',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.business_outlined),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  isExpanded: true,
                  value: _providers.any((p) => p.id == _selectedProviderId)
                      ? _selectedProviderId
                      : null,
                  hint: const Text('Selecciona una aseguradora'),
                  items: _providers.map((provider) {
                    return DropdownMenuItem<int>(
                      value: provider.id,
                      child: Text(provider.name),
                    );
                  }).toList(),
                  onChanged: _providers.isEmpty
                      ? null
                      : (value) {
                          setState(() {
                            _selectedProviderId = value;
                          });
                        },
                ),
              ),
            ),
            if (_providers.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'No hay aseguradoras disponibles.',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: (_isLoading || _loadingProviders || _providers.isEmpty)
                  ? null
                  : _createRequest,
              icon: Icon(_isLoading ? Icons.sync : Icons.send_outlined),
              label: Text(
                _isLoading ? 'Procesando solicitud...' : 'Enviar solicitud',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard() {
    final status = _currentRequest?.status;

    final step1 = _currentRequest != null;
    final step2 = status == 'processing' || status == 'completed';
    final step3 = status == 'completed';

    Widget processTile({
      required String title,
      required String subtitle,
      required bool active,
      required IconData icon,
    }) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: active ? Colors.indigo : Colors.grey.shade300,
            child: Icon(
              icon,
              size: 18,
              color: active ? Colors.white : Colors.black45,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.black87 : Colors.black45,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: active ? Colors.black54 : Colors.black38,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return ClientSectionCard(
      title: 'Estado del proceso',
      icon: Icons.route_outlined,
      child: Column(
        children: [
          processTile(
            title: 'Solicitud registrada',
            subtitle: 'La API recibió la solicitud y respondió de inmediato.',
            active: step1,
            icon: Icons.assignment_turned_in_outlined,
          ),
          const SizedBox(height: 16),
          processTile(
            title: 'Validación en segundo plano',
            subtitle: 'El worker procesa la solicitud sin bloquear al usuario.',
            active: step2,
            icon: Icons.settings_backup_restore,
          ),
          const SizedBox(height: 16),
          processTile(
            title: 'Resultado disponible',
            subtitle: 'El estado se actualiza automáticamente mediante polling.',
            active: step3,
            icon: Icons.check_circle_outline,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    if (_currentRequest == null) {
      return const ClientSectionCard(
        title: 'Seguimiento de solicitud',
        icon: Icons.visibility_outlined,
        child: _EmptyTrackingState(),
      );
    }

    return ClientSectionCard(
      title: 'Seguimiento de solicitud',
      icon: Icons.track_changes_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _infoRow('ID de solicitud', '${_currentRequest!.id}'),
          _infoRow('Cliente', _currentRequest!.clientName),
          _infoRow('Placa', _currentRequest!.vehiclePlate),
          _infoRow('Ubicación', _currentRequest!.location),
          _infoRow('Descripción', _currentRequest!.description),
          _infoRow('Aseguradora', _providerNameById(_currentRequest!.providerId)),
          _infoRow(
            'Técnico asignado',
            (_currentRequest!.assignedTechnician?.isNotEmpty ?? false)
                ? _currentRequest!.assignedTechnician!
                : 'Sin asignar',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Estado actual:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Chip(
                label: Text(
                  _statusLabel(_currentRequest!.status),
                  style: TextStyle(
                    color: _statusTextColor(_currentRequest!.status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                backgroundColor: _statusBgColor(_currentRequest!.status),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 15, color: Colors.black87),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistema de Asistencias Vehiculares'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const ClientHeroSection(),
            const ClientInfoBanner(),
            _buildFormCard(),
            _buildProgressCard(),
            _buildStatusCard(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _EmptyTrackingState extends StatelessWidget {
  const _EmptyTrackingState();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(Icons.inbox_outlined, size: 46, color: Colors.grey.shade500),
        const SizedBox(height: 12),
        const Text(
          'Aún no hay una solicitud activa',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        Text(
          'Cuando registres una solicitud, aquí verás el detalle y el estado del proceso.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade700),
        ),
      ],
    );
  }
}