import 'dart:io';
import 'package:path_provider/path_provider.dart';

class CacheService {
  // NOVA FUNÇÃO: Apenas calcula e retorna o tamanho do cache em MB.
  Future<double> getCacheSizeInMB() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      if (await cacheDir.exists()) {
        int dirSize = await _getDirSize(cacheDir);
        // Retorna o valor em Megabytes
        return dirSize / (1024 * 1024);
      }
      return 0.0;
    } catch (e) {
      print("Erro ao calcular o tamanho do cache: $e");
      return 0.0;
    }
  }

  // MODIFICADO: Agora retorna a quantidade de MB limpos como um double.
  Future<double> clearAppCache() async {
    double clearedSize = 0.0;
    try {
      final cacheDir = await getTemporaryDirectory();
      if (await cacheDir.exists()) {
        int dirSize = await _getDirSize(cacheDir);
        clearedSize = dirSize / (1024 * 1024); // Guarda o valor antes de apagar

        await cacheDir.delete(recursive: true);
        await cacheDir.create(recursive: true); // Recria o diretório vazio
        
        return clearedSize;
      }
      return 0.0;
    } catch (e) {
      print("Erro ao limpar o cache: $e");
      // Retorna 0 se deu erro, pois nada foi limpo
      return 0.0;
    }
  }

  // Função auxiliar interna, sem alterações.
  Future<int> _getDirSize(Directory dir) async {
    var files = await dir.list(recursive: true).toList();
    var size = 0;
    for (var file in files) {
      if (file is File) {
        size += await file.length();
      }
    }
    return size;
  }
}