import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../models/assistance_request.dart';
import '../../../models/provider.dart';
import '../../../services/assistance_service.dart';

class ClientRequestController {
  ClientRequestController({AssistanceService? service})
      : _service = service ?? AssistanceService();

  final AssistanceService _service;
  Timer? _pollingTimer;

  static const String lastRequestIdKey = 'last_request_id';

  Future<List<ProviderModel>> loadProviders() async {
    return _service.getProviders();
  }

  Future<AssistanceRequest?> restoreLastRequest({
    required void Function(AssistanceRequest result)? onUpdated,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final lastRequestId = prefs.getInt(lastRequestIdKey);

    if (lastRequestId == null) return null;

    try {
      final result = await _service.getRequestById(lastRequestId);

      onUpdated?.call(result);

      if (result.status != 'completed') {
        startPolling(
          requestId: lastRequestId,
          onUpdated: onUpdated,
        );
      }

      return result;
    } catch (_) {
      await prefs.remove(lastRequestIdKey);
      return null;
    }
  }

  Future<int> createRequest({
    required String clientName,
    required String vehiclePlate,
    required String location,
    required String description,
    required int providerId,
  }) async {
    final response = await _service.createRequest(
      clientName: clientName,
      vehiclePlate: vehiclePlate,
      location: location,
      description: description,
      providerId: providerId,
    );

    final requestId = response['id'] as int;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(lastRequestIdKey, requestId);

    return requestId;
  }

  void startPolling({
    required int requestId,
    required void Function(AssistanceRequest result)? onUpdated,
    void Function()? onCompleted,
    void Function()? onError,
  }) {
    _pollingTimer?.cancel();

    _pollingTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      try {
        final result = await _service.getRequestById(requestId);

        onUpdated?.call(result);

        if (result.status == 'completed') {
          timer.cancel();

          final prefs = await SharedPreferences.getInstance();
          await prefs.remove(lastRequestIdKey);

          onCompleted?.call();
        }
      } catch (_) {
        timer.cancel();
        onError?.call();
      }
    });
  }

  void stopPolling() {
    _pollingTimer?.cancel();
  }

  Future<void> clearLastRequestId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(lastRequestIdKey);
  }

  Future<AssistanceRequest> getRequestById(int id) {
    return _service.getRequestById(id);
  }
}