[CmdletBinding()]
param(
    [string]$GodotPath = "",
    [switch]$ExportarBuild
)

$ErrorActionPreference = "Stop"
$raizProjeto = Split-Path -Parent $PSScriptRoot
$appDataAnterior = $env:APPDATA
$perfilTemporario = ""

function Resolve-GodotExecutable {
    if (-not [string]::IsNullOrWhiteSpace($GodotPath)) {
        if (-not (Test-Path -LiteralPath $GodotPath -PathType Leaf)) {
            throw "Executável do Godot não encontrado: $GodotPath"
        }
        return (Resolve-Path -LiteralPath $GodotPath).Path
    }

    $comando = Get-Command godot -ErrorAction SilentlyContinue
    if ($null -ne $comando) {
        return $comando.Source
    }

    $pacotes = Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe"
    $candidato = Get-ChildItem -LiteralPath $pacotes -Filter "Godot*_console.exe" -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
    if ($null -eq $candidato) {
        throw "Godot não localizado. Passe -GodotPath com o executável console."
    }
    return $candidato.FullName
}

function Invoke-GodotVerificado {
    param(
        [Parameter(Mandatory = $true)][string]$Executavel,
        [Parameter(Mandatory = $true)][string[]]$Argumentos,
        [Parameter(Mandatory = $true)][string]$Rotulo,
        [switch]$UsarPerfilReal
    )

    $appDataDaChamada = $env:APPDATA
    if ($UsarPerfilReal) {
        # O editor exportador precisa localizar os templates instalados no
        # perfil real. O jogo exportado continua sendo executado no perfil
        # temporário e jamais recebe acesso aos saves do jogador.
        $env:APPDATA = $script:appDataAnterior
    }
    try {
        $linhas = & $Executavel @Argumentos 2>&1
        $codigo = $LASTEXITCODE
    }
    finally {
        $env:APPDATA = $appDataDaChamada
    }
    $texto = $linhas -join [Environment]::NewLine
    # Godot pode retornar 0 mesmo após falha de parser ao abrir uma cena. O
    # Output faz parte do contrato do gate, não apenas o código do processo.
    $temErro = $texto -match "(?m)(SCRIPT ERROR|ERROR:)"
    if ($codigo -ne 0 -or $temErro) {
        Write-Host $texto
        throw "$Rotulo falhou (exit=$codigo, erro_no_output=$temErro)."
    }
    Write-Host "PASS $Rotulo"
}

function Invoke-TestesPython {
    $python = Get-Command python -ErrorAction SilentlyContinue
    if ($null -eq $python) {
        throw "Python não localizado; necessário para validar as ferramentas de produção."
    }
    $valorAnterior = $env:PYTHONDONTWRITEBYTECODE
    $env:PYTHONDONTWRITEBYTECODE = "1"
    try {
        $linhas = & $python.Source -m unittest discover -s tools/tests -p "test_*.py" -v 2>&1
        $codigo = $LASTEXITCODE
    }
    finally {
        $env:PYTHONDONTWRITEBYTECODE = $valorAnterior
    }
    if ($codigo -ne 0) {
        Write-Host ($linhas -join [Environment]::NewLine)
        throw "testes das ferramentas Python falharam (exit=$codigo)."
    }
    Write-Host "PASS testes das ferramentas Python"
}

$cenasPublicas = @(
    "res://godot/scenes/ui/main_menu.tscn",
    "res://godot/scenes/vertical_slice.tscn",
    "res://godot/scenes/gardens_dead.tscn",
    "res://godot/scenes/memory_archive.tscn",
    "res://godot/scenes/freedom_threshold.tscn",
    "res://godot/scenes/sanctuary_final.tscn",
    "res://godot/scenes/dev/combat_lab.tscn"
)

try {
    $godot = Resolve-GodotExecutable
    $raizTemporaria = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
    $perfilTemporario = Join-Path $raizTemporaria ("echoes-validation-" + [Guid]::NewGuid().ToString("N"))
    $appDataValidacao = Join-Path $perfilTemporario "appdata"
    [IO.Directory]::CreateDirectory($appDataValidacao) | Out-Null
    # Todo processo Godot do gate deve ser incapaz de ler ou gravar o perfil do
    # jogador. Smokes públicos visitam salas e, sem este isolamento, produziam
    # sessões automatizadas plausíveis em `latest-session.json`.
    $env:APPDATA = $appDataValidacao
    Write-Host "QA perfil=APPDATA temporário isolado"
    Push-Location $raizProjeto
    try {
        Invoke-TestesPython
        $testes = Get-ChildItem -LiteralPath "godot/tests" -Filter "*_test.gd" -File | Sort-Object Name
        foreach ($teste in $testes) {
            Invoke-GodotVerificado -Executavel $godot `
                -Argumentos @("--headless", "--path", ".", "--script", "res://godot/tests/$($teste.Name)") `
                -Rotulo "teste $($teste.Name)"
        }

        foreach ($cena in $cenasPublicas) {
            Invoke-GodotVerificado -Executavel $godot `
                -Argumentos @("--headless", "--path", ".", "--quit-after", "20", $cena) `
                -Rotulo "smoke $cena"
        }

        if ($ExportarBuild) {
            $saida = "build/windows/EchoesOfDivinity.exe"
            Invoke-GodotVerificado -Executavel $godot `
                -Argumentos @("--headless", "--path", ".", "--export-release", "Windows Desktop", $saida) `
                -Rotulo "export Windows Desktop" `
                -UsarPerfilReal
            Invoke-GodotVerificado -Executavel (Resolve-Path -LiteralPath $saida).Path `
                -Argumentos @("--headless", "--quit-after", "20") `
                -Rotulo "smoke do executável exportado"
            & (Join-Path $PSScriptRoot "executar_playtest.ps1") -SomentePreparar | Out-Host
            Write-Host "PASS preparação reproduzível do playtest"
            $arquivo = Get-Item -LiteralPath $saida
            $hash = (Get-FileHash -LiteralPath $arquivo.FullName -Algorithm SHA256).Hash
            Write-Host "BUILD tamanho=$($arquivo.Length) sha256=$hash"
        }

        Write-Host "RESULTADO: $($testes.Count)/$($testes.Count) testes e $($cenasPublicas.Count)/$($cenasPublicas.Count) smokes aprovados."
    }
    finally {
        Pop-Location
    }
}
catch {
    Write-Error $_
    exit 1
}
finally {
    $env:APPDATA = $appDataAnterior
    if (-not [string]::IsNullOrWhiteSpace($perfilTemporario) -and (Test-Path -LiteralPath $perfilTemporario)) {
        $perfilResolvido = [IO.Path]::GetFullPath($perfilTemporario)
        $raizTemporaria = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
        $prefixoSeguro = $raizTemporaria.TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar + "echoes-validation-"
        if (-not $perfilResolvido.StartsWith($prefixoSeguro, [StringComparison]::OrdinalIgnoreCase)) {
            throw "Recusa ao remover perfil de validação fora da raiz esperada: $perfilResolvido"
        }
        [IO.Directory]::Delete($perfilResolvido, $true)
    }
}
