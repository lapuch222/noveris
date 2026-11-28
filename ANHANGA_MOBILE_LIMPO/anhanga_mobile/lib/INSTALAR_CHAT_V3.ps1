$ErrorActionPreference = 'Stop'
if (-not (Test-Path '.\pubspec.yaml') -or -not (Test-Path '.\lib\main.dart')) {
  Write-Host 'ERRO: abra a pasta original do Flutter onde estao pubspec.yaml e lib/main.dart.' -ForegroundColor Red
  exit 1
}
$data = Get-Date -Format 'yyyyMMdd_HHmmss'
if (Test-Path '.\lib\chatbot_screen.dart') {
  Copy-Item '.\lib\chatbot_screen.dart' ".\lib\chatbot_screen.dart.backup_$data.txt"
}
Copy-Item '.\lib\main.dart' ".\lib\main.dart.backup_chat_$data.txt"
$origem = Join-Path $PSScriptRoot 'chatbot_screen.dart'
if (-not (Test-Path $origem)) {
  Write-Host 'ERRO: deixe o script e chatbot_screen.dart juntos.' -ForegroundColor Red
  exit 1
}
Copy-Item $origem '.\lib\chatbot_screen.dart' -Force
$principal = Get-Content '.\lib\main.dart' -Raw -Encoding UTF8
if ($principal -notmatch "import 'chatbot_screen.dart';") {
  $principal = "import 'chatbot_screen.dart';`r`n" + $principal
}
if ($principal -notmatch 'floatingActionButton\s*:\s*FloatingActionButton') {
  $marcador = '      bottomNavigationBar: NavigationBar('
  if (-not $principal.Contains($marcador)) {
    Write-Host 'ALERTA: Tela V3 instalada, mas nao encontrei a barra para criar o botao. Main original preservado no backup.' -ForegroundColor Yellow
  } else {
    $botao = @'
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ChatbotScreen()),
        ),
        icon: const Icon(Icons.smart_toy),
        label: const Text('Chat IA'),
      ),
'@
    $principal = $principal.Replace($marcador, $botao + "`r`n" + $marcador)
  }
}
Set-Content '.\lib\main.dart' $principal -Encoding UTF8
Write-Host 'ANHANGA Chat V3 instalado localmente. Backups criados.' -ForegroundColor Green
flutter pub get
flutter analyze
