$ErrorActionPreference = 'Stop'
if (-not (Test-Path '.\pubspec.yaml') -or -not (Test-Path '.\lib\chatbot_screen.dart')) {
    throw 'Abra o PowerShell na pasta anhanga_mobile, onde estao pubspec.yaml e lib/chatbot_screen.dart.'
}
$source = Join-Path $PSScriptRoot 'anhanga_v6_tools.dart'
if (-not (Test-Path $source)) { throw 'O arquivo anhanga_v6_tools.dart nao foi encontrado junto ao instalador.' }
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$backup = Join-Path (Get-Location) "backup_anhanga_v6_$stamp"
New-Item -ItemType Directory -Path $backup -Force | Out-Null
Copy-Item '.\lib\chatbot_screen.dart' $backup
Copy-Item '.\pubspec.yaml' $backup
if (Test-Path '.\pubspec.lock') { Copy-Item '.\pubspec.lock' $backup }
$manifest = '.\android\app\src\main\AndroidManifest.xml'
if (-not (Test-Path $manifest)) { throw 'AndroidManifest.xml nao encontrado. Flutter Android nao esta configurado.' }
Copy-Item $manifest $backup
if (Test-Path '.\lib\anhanga_v6_tools.dart') { Copy-Item '.\lib\anhanga_v6_tools.dart' $backup }

$chat = Get-Content '.\lib\chatbot_screen.dart' -Raw -Encoding UTF8
$import = "import 'anhanga_v6_tools.dart';"
$marker = '        actions: ['
$send = "                IconButton(`n                  tooltip: 'Enviar pergunta',"
if (-not $chat.Contains($marker)) { throw 'A tela do chatbot mudou: nao encontrei actions do AppBar. Nenhum arquivo do chat foi modificado.' }
if (-not $chat.Contains($send) -and -not $chat.Contains("tooltip: 'Enviar pergunta'")) { throw 'A tela do chatbot mudou: nao encontrei o botao de envio. Nenhum arquivo foi modificado.' }

if (-not $chat.Contains($import)) { $chat = "$import`r`n$chat" }
if (-not $chat.Contains('const AnHangaPdfV6(')) {
    $actions = @'
          const AnHangaPdfV6(),
          IconButton(
            tooltip: 'Alerta de tempo V6',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AnHangaAlertaV6()),
            ),
          ),
'@
    $chat = $chat.Replace($marker, $marker + "`r`n" + $actions)
}
if (-not $chat.Contains('AnHangaVozV6(')) {
    $anchor = "                IconButton(`n                  tooltip: 'Enviar pergunta',"
    $voice = @'
                AnHangaVozV6(
                  enabled: !_enviando && !_carregando,
                  onRecognized: (textoReconhecido) {
                    if (mounted) setState(() => _texto.text = textoReconhecido);
                  },
                ),
'@
    # Aceita CRLF e LF nas instalacoes Windows, sem mexer em outro IconButton.
    $pattern = "(?m)^(\s*)IconButton\(\r?\n\s*tooltip: 'Enviar pergunta',"
    if ($chat -notmatch $pattern) { throw 'Botao de envio nao localizado para inserir o microfone. Arquivo original preservado.' }
    $chat = [regex]::Replace($chat, $pattern, { param($match) $voice + "`r`n" + $match.Value }, 1)
}

# Permissao Android de microfone e visibilidade do servico de reconhecimento.
$xml = Get-Content $manifest -Raw -Encoding UTF8
if ($xml -notmatch 'android.permission.RECORD_AUDIO') {
    $xml = $xml.Replace('<application', '<uses-permission android:name="android.permission.RECORD_AUDIO" />' + "`r`n    <application")
}
if ($xml -notmatch 'android.speech.RecognitionService') {
    $q = @'
    <queries>
        <intent>
            <action android:name="android.speech.RecognitionService" />
        </intent>
    </queries>
'@
    $xml = $xml.Replace('<application', $q + "`r`n    <application")
}
Copy-Item $source '.\lib\anhanga_v6_tools.dart' -Force
Set-Content '.\lib\chatbot_screen.dart' -Value $chat -Encoding UTF8
Set-Content $manifest -Value $xml -Encoding UTF8

Write-Host 'Instalando bibliotecas: voz, PDF e impressao/compartilhamento...' -ForegroundColor Cyan
flutter pub add speech_to_text pdf printing
if ($LASTEXITCODE -ne 0) { throw 'Falha ao instalar dependencias. Seus arquivos anteriores estao no backup.' }
Write-Host 'Formatando os arquivos da V6...' -ForegroundColor Cyan
dart format '.\lib\chatbot_screen.dart' '.\lib\anhanga_v6_tools.dart'
if ($LASTEXITCODE -ne 0) { throw 'Falha na formatacao; revise o Dart gerado.' }
Write-Host 'Executando analisador...' -ForegroundColor Cyan
flutter analyze
if ($LASTEXITCODE -ne 0) { throw 'flutter analyze encontrou avisos/erros. Envie a saida para correcao. Backups em ' + $backup }
Write-Host 'V6 instalada. Backups: ' $backup -ForegroundColor Green
Write-Host 'Execute flutter run; conceda permissao ao microfone no Android.' -ForegroundColor Green
