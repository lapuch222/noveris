$ErrorActionPreference = 'Stop'
if (-not (Test-Path '.\pubspec.yaml') -or -not (Test-Path '.\lib\chatbot_screen.dart')) {
  throw 'Abra o terminal na pasta anhanga_mobile, que contem pubspec.yaml e lib/chatbot_screen.dart.'
}
$origem = Join-Path $PSScriptRoot 'estatisticas_chat_v4.dart'
if (-not (Test-Path $origem)) { throw 'Arquivo estatisticas_chat_v4.dart nao encontrado ao lado do instalador.' }
$data = Get-Date -Format 'yyyyMMdd_HHmmss'
Copy-Item '.\lib\chatbot_screen.dart' ".\lib\chatbot_screen.dart.backup_v4_$data.txt"
if (Test-Path '.\lib\estatisticas_chat_v4.dart') {
  Copy-Item '.\lib\estatisticas_chat_v4.dart' ".\lib\estatisticas_chat_v4.dart.backup_v4_$data.txt"
}
Copy-Item $origem '.\lib\estatisticas_chat_v4.dart' -Force
$arquivo = '.\lib\chatbot_screen.dart'
$conteudo = Get-Content $arquivo -Raw -Encoding UTF8
if ($conteudo -notmatch "import 'estatisticas_chat_v4.dart';") {
  $conteudo = "import 'estatisticas_chat_v4.dart';`r`n" + $conteudo
}
if ($conteudo -notmatch 'const EstatisticasChatV4\(') {
  $marcador = "        actions: ["
  if (-not $conteudo.Contains($marcador)) { throw 'Nao encontrei o menu AppBar actions no chatbot V3. Backup preservado.' }
  $botao = @'
          IconButton(
            tooltip: 'Ver estatísticas e gráficos',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const EstatisticasChatV4()),
            ),
            icon: const Icon(Icons.bar_chart),
          ),
'@
  $conteudo = $conteudo.Replace($marcador, $marcador + "`r`n" + $botao)
}
Set-Content $arquivo $conteudo -Encoding UTF8
Write-Host 'V4 instalada: dashboard adicionado ao Chat IA. Backups salvos.' -ForegroundColor Green
Write-Host 'Formatando os arquivos Dart...' -ForegroundColor Cyan
dart format '.\lib\chatbot_screen.dart' '.\lib\estatisticas_chat_v4.dart'
Write-Host 'Verificando o Flutter...' -ForegroundColor Cyan
flutter analyze
