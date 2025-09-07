import 'package:flutter/material.dart';

class DicasSegurancaScreen extends StatelessWidget {
  const DicasSegurancaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dicas de Segurança'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(8.0),
        children: const [
          _DicaTile(
            icon: Icons.vpn_key_sharp,
            title: 'Use Senhas Fortes e Únicas',
            subtitle: 'Combine letras maiúsculas, minúsculas, números e símbolos. Use um gerenciador de senhas.',
          ),
          _DicaTile(
            icon: Icons.router_sharp,
            title: 'Proteja seu Roteador Wi-Fi',
            subtitle: 'Altere a senha de administrador padrão e use criptografia WPA3 (ou WPA2).',
          ),
          _DicaTile(
            icon: Icons.system_update_sharp,
            title: 'Mantenha Dispositivos Atualizados',
            subtitle: 'Instale atualizações de segurança para o sistema operacional, apps e firmware do roteador.',
          ),
          _DicaTile(
            icon: Icons.public_off_sharp,
            title: 'Cuidado com Redes Públicas',
            subtitle: 'Evite transações financeiras ou acesso a dados sensíveis. Se precisar, use uma VPN confiável.',
          ),
           _DicaTile(
            icon: Icons.phishing_sharp,
            title: 'Atenção ao Phishing',
            subtitle: 'Desconfie de e-mails e mensagens suspeitas que pedem informações pessoais ou logins.',
          ),
        ],
      ),
    );
  }
}

class _DicaTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _DicaTile({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 8.0),
      child: ListTile(
        leading: Icon(icon, color: Colors.deepPurple, size: 40),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        contentPadding: const EdgeInsets.all(16),
      ),
    );
  }
}