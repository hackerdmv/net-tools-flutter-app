import 'dart:async';
import 'dart:io'; // <-- ESSENCIAL para a nova funcionalidade!
import 'package:network_info_plus/network_info_plus.dart';
import 'package:network_discovery/network_discovery.dart';

class NetworkService {
  final NetworkInfo _networkInfo = NetworkInfo();

  Future<Map<String, String>> getDeviceInfo() async {
    // ... (código existente sem alterações)
    String? ssid;
    String? ipAddress;
    String? gateway;
    
    try {
      ssid = await _networkInfo.getWifiName();
      ipAddress = await _networkInfo.getWifiIP();
      gateway = await _networkInfo.getWifiGatewayIP();
    } catch (e) {
      print("Erro ao obter informações do dispositivo: $e");
      ssid = "Erro";
      ipAddress = "Erro";
      gateway = "Erro";
    }

    return {
      'Sua Rede (SSID)': ssid?.replaceAll('"', '') ?? 'Não conectado',
      'Seu IP Local': ipAddress ?? 'Indisponível',
      'Seu Gateway Padrão': gateway ?? 'Indisponível',
    };
  }

  Stream<NetworkAddress> discoverDevices(String subnet) {
    // ... (código existente sem alterações)
    return NetworkDiscovery.discover(subnet, 80);
  }

  // NOVA FERRAMENTA PENTEST: Resolvedor de Domínio
  Future<String> getIpForDomain(String domain) async {
    try {
      // Usa o 'dart:io' para fazer a busca DNS
      final result = await InternetAddress.lookup(domain);
      if (result.isNotEmpty) {
        // Retorna o primeiro endereço de IP encontrado
        return result.first.address;
      }
      return "Nenhum IP encontrado.";
    } on SocketException catch (_) {
      // Trata erros de conexão ou domínio inválido
      return "Domínio não encontrado ou sem conexão.";
    } catch (e) {
      return "Ocorreu um erro inesperado.";
    }
  }
}