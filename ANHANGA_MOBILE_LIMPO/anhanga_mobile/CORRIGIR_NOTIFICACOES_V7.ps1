$ErrorActionPreference = 'Stop'

# Execute a partir da pasta anhanga_mobile.
$arquivo = Join-Path (Get-Location) 'android\app\src\main\kotlin\com\noveris\anhanga_mobile\MainActivity.kt'
$manifesto = Join-Path (Get-Location) 'android\app\src\main\AndroidManifest.xml'
if (!(Test-Path $arquivo) -or !(Test-Path $manifesto)) {
    throw 'Execute este script dentro de C:\Users\alela\Downloads\anhanga_mobile.'
}

$texto = [System.IO.File]::ReadAllText($arquivo)
$man = [System.IO.File]::ReadAllText($manifesto)
if (!$man.Contains('android.permission.POST_NOTIFICATIONS')) {
    throw 'Manifesto sem POST_NOTIFICATIONS. Verifique antes de alterar o codigo.'
}
if ($texto.Contains('ANHANGA_V7_PEDIR_NOTIFICACOES')) {
    Write-Host 'Permissao V7 ja instalada. Nenhuma mudanca necessaria.' -ForegroundColor Yellow
    exit 0
}

$alvo = '(?m)^(\s*)else\s*->\s*\{\s*\r?\n(\s*)enviarAcao\('
# Substitui exclusivamente o bloco de iniciarSessao para evitar outros branches.
$inicio = $texto.IndexOf('"iniciarSessao" -> {')
$fim = $texto.IndexOf('"pausarSessao" -> {', $inicio)
if ($inicio -lt 0 -or $fim -lt 0 -or $fim -le $inicio) {
    throw 'Blocos iniciarSessao/pausarSessao nao encontrados. Nenhum arquivo alterado.'
}
$trecho = $texto.Substring($inicio, $fim - $inicio)
$match = [regex]::Match($trecho,$alvo)
if (!$match.Success) { throw 'Nao foi possivel localizar o inicio de sessao. Nenhum arquivo alterado.' }
$indent = $match.Groups[2].Value
$novo = @'
// ANHANGA_V7_PEDIR_NOTIFICACOES: permissão em tempo de execução (Android 13+).
// A sessão continua funcionando mesmo se o jogador negar a autorização.
if (
    Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
    ContextCompat.checkSelfPermission(
        this,
        Manifest.permission.POST_NOTIFICATIONS
    ) != PackageManager.PERMISSION_GRANTED
) {
    ActivityCompat.requestPermissions(
        this,
        arrayOf(Manifest.permission.POST_NOTIFICATIONS),
        8307
    )
}
'@
$nl = if ($texto.Contains("`r`n")) { "`r`n" } else { "`n" }
$formatted = ($novo -split '\r?\n' | ForEach-Object { if ($_ -ne '') { $indent + $_ } }) -join $nl
$replacement = $match.Groups[1].Value + 'else -> {' + $nl + $formatted + $nl + $indent + 'enviarAcao('
$trecho = $trecho.Substring(0,$match.Index) + $replacement + $trecho.Substring($match.Index+$match.Length)
$texto = $texto.Substring(0,$inicio) + $trecho + $texto.Substring($fim)
if (!$texto.Contains('import android.Manifest')) {
    $texto = $texto -replace 'import android.content.Intent', "import android.Manifest${nl}import android.content.Intent"
}
if (!$texto.Contains('import androidx.core.app.ActivityCompat')) {
    $texto = $texto -replace 'import androidx.core.content.ContextCompat', "import androidx.core.app.ActivityCompat${nl}import androidx.core.content.ContextCompat"
}
$backup = "$arquivo.backup_v7_$(Get-Date -Format yyyyMMdd_HHmmss)"
Copy-Item -LiteralPath $arquivo -Destination $backup -ErrorAction Stop
[System.IO.File]::WriteAllText($arquivo, $texto, (New-Object System.Text.UTF8Encoding($false)))
Write-Host 'Permissao Android 13+ adicionada ao iniciar sessao.' -ForegroundColor Green
Write-Host "Backup: $backup"
Write-Host 'Agora execute: flutter run'
