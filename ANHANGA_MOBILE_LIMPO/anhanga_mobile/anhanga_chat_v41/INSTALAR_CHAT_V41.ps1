$ErrorActionPreference = 'Stop'
if (-not (Test-Path '.\pubspec.yaml') -or -not (Test-Path '.\lib\chatbot_screen.dart')) {
  throw 'Abra o PowerShell na pasta anhanga_mobile, com pubspec.yaml e lib/chatbot_screen.dart.'
}
$origem = Join-Path $PSScriptRoot 'estatisticas_chat_v4.dart'
if (-not (Test-Path $origem)) {
  throw 'Arquivo estatisticas_chat_v4.dart nao encontrado junto ao instalador.'
}
if (-not (Test-Path '.\lib\estatisticas_chat_v4.dart')) {
  throw 'Instale a V4 primeiro: lib/estatisticas_chat_v4.dart nao encontrado.'
}
$data = Get-Date -Format 'yyyyMMdd_HHmmss'
Copy-Item '.\lib\estatisticas_chat_v4.dart' ".\lib\estatisticas_chat_v4.dart.backup_v41_$data.txt"
Copy-Item $origem '.\lib\estatisticas_chat_v4.dart' -Force
Write-Host 'ANHANGA V4.1: ranking corrigido com id_jogo, medalhas e registros sem nome separados.' -ForegroundColor Green
Write-Host 'Backup salvo. main.dart e chatbot_screen.dart nao foram alterados.' -ForegroundColor Cyan
dart format '.\lib\estatisticas_chat_v4.dart'
flutter analyze
