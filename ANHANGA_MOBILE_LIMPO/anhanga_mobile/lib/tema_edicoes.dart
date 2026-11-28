import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum EdicaoVisual { original, neonSunset }

class TemaEdicoes {
  static const _chave = 'anhanga_edicao_visual';
  static final ValueNotifier<EdicaoVisual> edicao =
      ValueNotifier(EdicaoVisual.original);

  static Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    edicao.value = prefs.getString(_chave) == 'neon_sunset'
        ? EdicaoVisual.neonSunset : EdicaoVisual.original;
  }

  static Future<void> equipar(EdicaoVisual nova) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chave,
        nova == EdicaoVisual.neonSunset ? 'neon_sunset' : 'original');
    edicao.value = nova;
  }
}
