import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:network_discovery/network_discovery.dart';
import '../services/network_service.dart';
import 'dicas_seguranca_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final NetworkService _networkService = NetworkService();
  
  Map<String, String>? _deviceInfo;
  final List<NetworkAddress> _discoveredDevices = [];
  StreamSubscription<NetworkAddress>? _scanSubscription;
  double _scanProgress = 0;
  bool _isScanning = false;

  @override
  void dispose() {
    _scanSubscription?.cancel();
    super.dispose();
  }

  Future<void> _startFullScan() async {
    // ... (código existente sem alterações)
    setState(() {
      _isScanning = true;
      _discoveredDevices.clear();
      _scanProgress = 0;
      _deviceInfo = null;
    });

    final connectivityResult = await (Connectivity().checkConnectivity());
    if (!connectivityResult.contains(ConnectivityResult.wifi)) {
      _showError("Wi-Fi desligado. Por favor, conecte-se para escanear.");
      return;
    }

    var permStatus = await Permission.location.request();
    if (!permStatus.isGranted) {
      _showError("A permissão de localização é necessária para o scan.");
      return;
    }

    _deviceInfo = await _networkService.getDeviceInfo();
    setState(() {});

    final ip = _deviceInfo?['Seu IP Local'];
    if (ip == null) {
      _showError("Não foi possível obter o seu IP. Tente novamente.");
      return;
    }
    
    final subnet = ip.substring(0, ip.lastIndexOf('.'));

    _scanSubscription = _networkService.discoverDevices(subnet).listen((NetworkAddress device) {
      if(mounted) setState(() => _discoveredDevices.add(device));
    }, onDone: () {
      if(mounted) setState(() => _isScanning = false);
    }, onError: (e) {
       _showError("Erro durante o scan: $e");
    });

    Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (!_isScanning || !mounted) {
        timer.cancel();
        if(mounted) setState(() => _scanProgress = 1.0);
      } else {
        setState(() => _scanProgress = (_scanProgress + 0.01).clamp(0.0, 1.0));
      }
    });
  }

  void _showError(String message) {
    if(mounted) {
      setState(() => _isScanning = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
    }
  }

  // NOVA FUNÇÃO: Abre o pop-up para consulta de domínio
  void _showDomainLookupDialog() {
    final controller = TextEditingController();
    String? resultText;
    bool isLookingUp = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder( // Essencial para atualizar o conteúdo do pop-up
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Consultar IP de Domínio'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      labelText: 'Ex: google.com',
                      border: OutlineInputBorder(),
                    ),
                    autofocus: true,
                  ),
                  const SizedBox(height: 16),
                  if (isLookingUp)
                    const CircularProgressIndicator()
                  else if (resultText != null)
                    Text(resultText!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar')),
                ElevatedButton(
                  onPressed: isLookingUp ? null : () async {
                    setDialogState(() {
                      isLookingUp = true;
                      resultText = null;
                    });
                    
                    final ip = await _networkService.getIpForDomain(controller.text.trim());
                    
                    setDialogState(() {
                      isLookingUp = false;
                      resultText = 'IP: $ip';
                    });
                  },
                  child: const Text('Consultar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔥 NetTools Dashboard'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.security),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DicasSegurancaScreen())),
            tooltip: 'Dicas de Segurança',
          ),
        ],
      ),
      body: Column(
        children: [
          // ... (O restante do código do scan continua o mesmo)
          if (_deviceInfo != null)
            Card(
              margin: const EdgeInsets.all(16),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: _deviceInfo!.entries.map((entry) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      children: [
                        Text('${entry.key}: ', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Expanded(child: Text(entry.value, overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  )).toList(),
                ),
              ),
            ),
          
          if (_isScanning)
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 8.0),
              child: LinearProgressIndicator(value: _scanProgress),
            ),

          Expanded(
            child: _discoveredDevices.isEmpty && !_isScanning
                ? const Center(child: Text("Nenhum dispositivo encontrado.\nToque para escanear a rede.", style: TextStyle(fontSize: 16), textAlign: TextAlign.center,))
                : ListView.builder(
                    itemCount: _discoveredDevices.length,
                    itemBuilder: (context, index) {
                      final device = _discoveredDevices[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: const Icon(Icons.computer, color: Colors.green),
                          title: Text('IP: ${device.ip}'),
                          subtitle: const Text('Dispositivo Ativo'),
                        ),
                      );
                    },
                  ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton.icon(
                  onPressed: _isScanning ? null : _startFullScan,
                  icon: _isScanning ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3.0)) : const Icon(Icons.radar),
                  label: Text(_isScanning ? 'Escaneando... (${(_scanProgress * 100).toInt()}%)' : 'Escanear Rede Toda'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(fontSize: 18),
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),

                // BOTÃO NOVO: Chama a função que abre o pop-up
                OutlinedButton.icon(
                  onPressed: _showDomainLookupDialog,
                  icon: const Icon(Icons.dns),
                  label: const Text('Consultar Domínio (IP)'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}