<#
.SYNOPSIS
Executa uma rodada humana reproduzível e arquiva sua evidência local.

.DESCRIPTION
Por padrão inicia a build com APPDATA temporário, garantindo save limpo sem
tocar no perfil pessoal. Ao encerrar, copia sessão e save final, gera o
diagnóstico e remove o perfil temporário.

.PARAMETER SomentePreparar
Valida build, hash e modo de perfil sem abrir o jogo ou criar temporários.

.PARAMETER UsarPerfilExistente
Desativa o isolamento e executa com o user:// normal do usuário.
#>
[CmdletBinding()]
param(
    [string]$CaminhoBuild = "",
    [string]$PastaSaida = "",
    [switch]$SomentePreparar,
    [switch]$UsarPerfilExistente
)

$ErrorActionPreference = "Stop"
$raizProjeto = Split-Path -Parent $PSScriptRoot

function Obter-ValorSeguro {
    param(
        [Parameter(Mandatory = $true)][scriptblock]$Consulta,
        [string]$Fallback = "não disponível"
    )
    try {
        $valor = & $Consulta
        if ($null -eq $valor -or [string]::IsNullOrWhiteSpace([string]$valor)) {
            return $Fallback
        }
        return [string]$valor
    }
    catch {
        return $Fallback
    }
}

function Remover-PerfilTemporario {
    param([string]$Caminho)
    if ([string]::IsNullOrWhiteSpace($Caminho) -or -not [IO.Directory]::Exists($Caminho)) {
        return
    }
    $resolvido = [IO.Path]::GetFullPath($Caminho)
    $raizTemporaria = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
    if (-not $resolvido.StartsWith($raizTemporaria, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Recusa ao remover perfil fora da pasta temporária: $resolvido"
    }
    [IO.Directory]::Delete($resolvido, $true)
}

if ([string]::IsNullOrWhiteSpace($CaminhoBuild)) {
    $CaminhoBuild = Join-Path $raizProjeto "build\windows\EchoesOfDivinity.exe"
}
elseif (-not [IO.Path]::IsPathRooted($CaminhoBuild)) {
    $CaminhoBuild = Join-Path $raizProjeto $CaminhoBuild
}

if (-not (Test-Path -LiteralPath $CaminhoBuild -PathType Leaf)) {
    throw "Build de playtest não encontrada: $CaminhoBuild. Execute .\tools\validar_godot.ps1 -ExportarBuild."
}
$build = Get-Item -LiteralPath $CaminhoBuild
$hashBuild = (Get-FileHash -LiteralPath $build.FullName -Algorithm SHA256).Hash

if ([string]::IsNullOrWhiteSpace($env:APPDATA)) {
    throw "APPDATA não está definido; não é possível localizar a telemetria local do Godot."
}
$modoPerfil = if ($UsarPerfilExistente) { "perfil existente" } else { "perfil temporário limpo" }
$telemetriaPrevista = if ($UsarPerfilExistente) {
    Join-Path $env:APPDATA "Godot\app_userdata\Echoes of Divinity\playtests"
}
else {
    "pasta temporária exclusiva da rodada"
}

Write-Host "PLAYTEST build=$($build.FullName)"
Write-Host "PLAYTEST tamanho=$($build.Length) sha256=$hashBuild"
Write-Host "PLAYTEST perfil=$modoPerfil"
Write-Host "PLAYTEST telemetria=$telemetriaPrevista"
Write-Host "Use áudio ligado e não explique controles, Ecos ou rota ao jogador."

if ($SomentePreparar) {
    Write-Host "PREPARAÇÃO APROVADA: build presente e caminhos resolvidos; nenhuma sessão foi iniciada."
    return
}

if ([string]::IsNullOrWhiteSpace($PastaSaida)) {
    $PastaSaida = Join-Path $raizProjeto "artifacts\playtests"
}
elseif (-not [IO.Path]::IsPathRooted($PastaSaida)) {
    $PastaSaida = Join-Path $raizProjeto $PastaSaida
}
New-Item -ItemType Directory -Path $PastaSaida -Force | Out-Null

$perfilTemporarioRaiz = ""
$appDataRodada = $env:APPDATA
if (-not $UsarPerfilExistente) {
    $perfilTemporarioRaiz = Join-Path ([IO.Path]::GetTempPath()) ("echoes-playtest-" + [Guid]::NewGuid().ToString("N"))
    $appDataRodada = Join-Path $perfilTemporarioRaiz "appdata"
    New-Item -ItemType Directory -Path $appDataRodada -Force | Out-Null
}
$pastaDadosRodada = Join-Path $appDataRodada "Godot\app_userdata\Echoes of Divinity"
$pastaTelemetria = Join-Path $pastaDadosRodada "playtests"

$inicioUtc = [DateTime]::UtcNow
try {
    if ($UsarPerfilExistente) {
        $processo = Start-Process -FilePath $build.FullName -PassThru -Wait
    }
    else {
        # ProcessStartInfo funciona também no Windows PowerShell 5.1, onde
        # Start-Process ainda não possui o parâmetro -Environment.
        $inicioProcesso = [Diagnostics.ProcessStartInfo]::new()
        $inicioProcesso.FileName = $build.FullName
        $inicioProcesso.WorkingDirectory = $build.DirectoryName
        $inicioProcesso.UseShellExecute = $false
        $inicioProcesso.EnvironmentVariables["APPDATA"] = $appDataRodada
        $processo = [Diagnostics.Process]::Start($inicioProcesso)
        $processo.WaitForExit()
    }
}
catch {
    Remover-PerfilTemporario $perfilTemporarioRaiz
    throw
}
$codigoSaida = $processo.ExitCode

$sessao = $null
if (Test-Path -LiteralPath $pastaTelemetria -PathType Container) {
    $sessao = Get-ChildItem -LiteralPath $pastaTelemetria -Filter "session-*.json" -File |
        Where-Object {
            $_.Name -notlike "*.backup.json" -and
            $_.Name -notlike "*.pending.json" -and
            $_.LastWriteTimeUtc -ge $inicioUtc.AddSeconds(-2)
        } |
        Sort-Object LastWriteTimeUtc -Descending |
        Select-Object -First 1
}

if ($null -eq $sessao) {
    Remover-PerfilTemporario $perfilTemporarioRaiz
    throw "A build encerrou com código $codigoSaida, mas nenhuma sessão jogável nova foi arquivada. Entre em uma sala antes de sair e confira permissões em $pastaTelemetria."
}

$carimbo = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$baseRodada = "rodada-$carimbo"
$copiaSessao = Join-Path $PastaSaida "$baseRodada-sessao.json"
$copiaSave = Join-Path $PastaSaida "$baseRodada-save-final.json"
$relatorio = Join-Path $PastaSaida "$baseRodada-diagnostico.md"
$registro = Join-Path $PastaSaida "$baseRodada-registro.md"
$saveRodada = Join-Path $pastaDadosRodada "echoes_of_divinity_save.json"
$savePreservado = "não gerado"
try {
    Copy-Item -LiteralPath $sessao.FullName -Destination $copiaSessao
    if (Test-Path -LiteralPath $saveRodada -PathType Leaf) {
        Copy-Item -LiteralPath $saveRodada -Destination $copiaSave
        $savePreservado = [IO.Path]::GetFileName($copiaSave)
    }
}
finally {
    Remover-PerfilTemporario $perfilTemporarioRaiz
}

$python = Get-Command python -ErrorAction SilentlyContinue
if ($null -eq $python) {
    throw "Python não localizado; a sessão foi preservada em $copiaSessao, mas o diagnóstico não pôde ser gerado."
}
$analisador = Join-Path $PSScriptRoot "analisar_playtest.py"
& $python.Source $analisador --arquivo $copiaSessao --saida $relatorio | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw "O analisador rejeitou a sessão (exit=$LASTEXITCODE). A evidência bruta foi preservada em $copiaSessao."
}

$sistema = Obter-ValorSeguro { (Get-CimInstance Win32_OperatingSystem).Caption }
$processador = Obter-ValorSeguro { (Get-CimInstance Win32_Processor | Select-Object -First 1).Name }
$placas = Obter-ValorSeguro {
    ((Get-CimInstance Win32_VideoController).Name | Sort-Object -Unique) -join "; "
}
$memoria = Obter-ValorSeguro {
    $bytes = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory
    "{0:N1} GB" -f ($bytes / 1GB)
}
$resolucoes = Obter-ValorSeguro {
    (Get-CimInstance Win32_VideoController |
        Where-Object { $_.CurrentHorizontalResolution -and $_.CurrentVerticalResolution } |
        ForEach-Object { "$($_.CurrentHorizontalResolution)x$($_.CurrentVerticalResolution)" } |
        Sort-Object -Unique) -join "; "
}

$conteudoRegistro = @"
# Registro humano de playtest — $carimbo

## Evidência técnica

- Build: ``$($build.Name)``
- Tamanho: $($build.Length) bytes
- SHA-256: ``$hashBuild``
- Código de saída: $codigoSaida
- Perfil: $modoPerfil
- Sessão: ``$([IO.Path]::GetFileName($copiaSessao))``
- Save final: ``$savePreservado``
- Diagnóstico: ``$([IO.Path]::GetFileName($relatorio))``
- Sistema: $sistema
- CPU: $processador
- GPU: $placas
- Memória: $memoria
- Resolução detectada: $resolucoes
- Dispositivo de entrada: preencher
- Experiência com metroidvanias: preencher

## Observação humana

- Duração total:
- Rota percebida:
- Mortes e causa declarada:
- Hesitações maiores que 2,5 s:
- P0:
- P1:
- P2:
- Momento mais memorável:
- Intenção de wishlist e motivo:
- Correções decididas:

## Perguntas pós-sessão

1. Qual era seu objetivo nos primeiros cinco minutos?
2. O que cada Eco faz de diferente em combate e exploração?
3. Onde você voltaria com uma habilidade nova?
4. Quais dois inimigos exigiram respostas diferentes?
5. Por que você recebeu dano ou morreu contra o Arauto?
6. Qual imagem, som ou momento você lembrará amanhã?
7. O que ainda parece protótipo, genérico ou fora do mundo?
8. Você adicionaria o jogo à lista de desejos? Por quê?

O diagnóstico automatizado localiza fatos e sinais. Vídeo, entrevista e este
registro continuam sendo a autoridade para peso, clareza, prazer e severidade.
"@
[IO.File]::WriteAllText($registro, $conteudoRegistro, [Text.UTF8Encoding]::new($false))

Write-Host "PLAYTEST concluído com código $codigoSaida"
Write-Host "PLAYTEST sessão=$copiaSessao"
if ($savePreservado -ne "não gerado") {
    Write-Host "PLAYTEST save=$copiaSave"
}
Write-Host "PLAYTEST diagnóstico=$relatorio"
Write-Host "PLAYTEST registro=$registro"
if ($codigoSaida -ne 0) {
    throw "A build encerrou com código $codigoSaida. A sessão e os relatórios foram preservados para diagnóstico."
}
