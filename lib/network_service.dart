import 'package:network_info_plus/network_info_plus.dart';

class NetworkService {
  final NetworkInfo _networkInfo = NetworkInfo();

  Future<Map<String, String>> getNetworkInfo() async {
    String? ssid;
    String? ipAddress;
    String? gateway;
    String dnsServers = 'Indisponível (requer código nativo)';

    try {
      ssid = await _networkInfo.getWifiName();
      ipAddress = await _networkInfo.getWifiIP();
      gateway = await _networkInfo.getWifiGatewayIP();
    } catch (e) {
      print("Erro ao obter informações de rede: $e");
      ssid = "Sem conexão Wi-Fi";
      ipAddress = "Verifique a conexão";
      gateway = "Não encontrado";
    }

    return {
      'SSID': ssid?.replaceAll('"', '') ?? 'Não conectado',
      'IP Local': ipAddress ?? 'Indisponível',
      'Gateway Padrão': gateway ?? 'Indisponível',
      'Servidores DNS': dnsServers,
    };
  }
}