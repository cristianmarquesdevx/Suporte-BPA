#requires -Version 5.1
<#
.SYNOPSIS
    Gera um PDF A4 a partir de um arquivo HTML usando o Microsoft Edge headless.

.DESCRIPTION
    Script determinístico para os manuais técnicos da SEMUSA. Localiza o
    Microsoft Edge, valida a entrada, executa a impressão headless com
    --print-to-pdf e só publica o PDF de saída depois de conferir o cabeçalho
    e o tamanho do arquivo gerado.

    Funciona com caminhos que contêm espaços e caracteres acentuados. Usa um
    perfil temporário exclusivo do Edge para não interferir em sessões abertas
    e limpa os artefatos temporários ao final.

.PARAMETER HtmlEntrada
    Caminho do HTML de entrada. Pode ser absoluto ou relativo ao diretório atual.

.PARAMETER PdfSaida
    Caminho do PDF de saída. O diretório é criado automaticamente, se necessário.

.PARAMETER EdgePath
    Caminho opcional do msedge.exe. Se omitido, o script procura nas localizações
    padrão, no registro do Windows e no PATH.

.PARAMETER Abrir
    Abre o PDF no visualizador padrão após a geração bem-sucedida.

.EXAMPLE
    .\gerar-pdf.ps1 -HtmlEntrada ..\template\exemplo-manual.html `
                    -PdfSaida ..\template\exemplo-manual.pdf

.EXAMPLE
    .\gerar-pdf.ps1 -HtmlEntrada "C:\Manuais\BPA\manual.html" `
                    -PdfSaida "C:\Manuais\BPA\manual BPA.pdf" -Abrir

.NOTES
    Requisitos: Windows 10/11, Microsoft Edge e PowerShell 5.1+.
    Não requer internet, Python, Node.js ou instalação de dependências.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [Alias('Entrada')]
    [ValidateNotNullOrEmpty()]
    [string]$HtmlEntrada,

    [Parameter(Mandatory = $true, Position = 1)]
    [Alias('Saida')]
    [ValidateNotNullOrEmpty()]
    [string]$PdfSaida,

    [Parameter()]
    [string]$EdgePath,

    [Parameter()]
    [switch]$Abrir
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Exibe mensagens acentuadas corretamente no console do Windows PowerShell.
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
}
catch {
    # Alguns hosts não permitem alterar a codificação; segue sem impacto.
}

# -----------------------------------------------------------------------------
# Funções auxiliares
# -----------------------------------------------------------------------------

function ConvertTo-FullPath {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    $expanded = [Environment]::ExpandEnvironmentVariables($Path.Trim())

    if ($expanded.StartsWith('~')) {
        $relative = $expanded.Substring(1).TrimStart('\', '/')
        $expanded = Join-Path -Path $HOME -ChildPath $relative
    }

    if ([System.IO.Path]::IsPathRooted($expanded)) {
        return [System.IO.Path]::GetFullPath($expanded)
    }

    return [System.IO.Path]::GetFullPath((Join-Path -Path (Get-Location).ProviderPath -ChildPath $expanded))
}

function Find-MicrosoftEdge {
    $candidates = New-Object System.Collections.Generic.List[string]

    if ($env:ProgramFiles) {
        $candidates.Add((Join-Path $env:ProgramFiles 'Microsoft\Edge\Application\msedge.exe'))
    }
    if (${env:ProgramFiles(x86)}) {
        $candidates.Add((Join-Path ${env:ProgramFiles(x86)} 'Microsoft\Edge\Application\msedge.exe'))
    }
    if ($env:LOCALAPPDATA) {
        $candidates.Add((Join-Path $env:LOCALAPPDATA 'Microsoft\Edge\Application\msedge.exe'))
    }

    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath $candidate -PathType Leaf) {
            return (Resolve-Path -LiteralPath $candidate).ProviderPath
        }
    }

    $command = Get-Command -Name 'msedge.exe' -ErrorAction SilentlyContinue
    if ($command -and $command.Source -and (Test-Path -LiteralPath $command.Source -PathType Leaf)) {
        return $command.Source
    }

    foreach ($hive in @('HKLM:', 'HKCU:')) {
        $registryPath = "$hive\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe"
        try {
            $item = Get-ItemProperty -Path $registryPath -ErrorAction Stop
            $registered = $item.'(default)'
            if ($registered -and (Test-Path -LiteralPath $registered -PathType Leaf)) {
                return (Resolve-Path -LiteralPath $registered).ProviderPath
            }
        }
        catch {
            # Chave ausente: continua a busca.
        }
    }

    return $null
}

function Test-PdfFile {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        return $false
    }

    $item = Get-Item -LiteralPath $Path
    if ($item.Length -lt 1024) {
        return $false
    }

    $stream = [System.IO.File]::OpenRead($Path)
    try {
        $buffer = New-Object byte[] 5
        $read = $stream.Read($buffer, 0, 5)
        if ($read -lt 5) {
            return $false
        }
        $signature = [System.Text.Encoding]::ASCII.GetString($buffer)
        if ($signature -ne '%PDF-') {
            return $false
        }

        # Um PDF truncado pode começar com %PDF- mas não terminar com %%EOF.
        $tailSize = [int][Math]::Min(2048, $item.Length)
        $stream.Seek(-$tailSize, [System.IO.SeekOrigin]::End) | Out-Null
        $tailBuffer = New-Object byte[] $tailSize
        $tailRead = $stream.Read($tailBuffer, 0, $tailSize)
        $tail = [System.Text.Encoding]::ASCII.GetString($tailBuffer, 0, $tailRead)
        return $tail.Contains('%%EOF')
    }
    finally {
        $stream.Dispose()
    }
}

function Get-PdfPageCountEstimate {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    # Leitura binária simples apenas para relatar a quantidade de páginas.
    # Não é usada como critério de falha: o PDF já foi validado pelo cabeçalho.
    try {
        $bytes = [System.IO.File]::ReadAllBytes($Path)
        $encoding = [System.Text.Encoding]::GetEncoding(28591) # ISO-8859-1
        $text = $encoding.GetString($bytes)
        $matches = [regex]::Matches($text, '/Type\s*/Page\b')
        if ($matches.Count -gt 0) {
            return $matches.Count
        }
    }
    catch {
        # A contagem é informativa; ignora falhas de leitura.
    }

    return $null
}

# -----------------------------------------------------------------------------
# Validação de entrada e localização do Edge
# -----------------------------------------------------------------------------

$htmlFullPath = ConvertTo-FullPath -Path $HtmlEntrada
$pdfFullPath = ConvertTo-FullPath -Path $PdfSaida

if ([string]::IsNullOrWhiteSpace([System.IO.Path]::GetExtension($pdfFullPath))) {
    $pdfFullPath = "$pdfFullPath.pdf"
}

if (-not (Test-Path -LiteralPath $htmlFullPath -PathType Leaf)) {
    throw "HTML de entrada não encontrado: $htmlFullPath"
}

$htmlExtension = [System.IO.Path]::GetExtension($htmlFullPath).ToLowerInvariant()
if ($htmlExtension -notin @('.html', '.htm')) {
    throw "O arquivo de entrada deve ser .html ou .htm. Recebido: $htmlFullPath"
}

if ($EdgePath) {
    $edgeExe = ConvertTo-FullPath -Path $EdgePath
    if (-not (Test-Path -LiteralPath $edgeExe -PathType Leaf)) {
        throw "Microsoft Edge não encontrado no caminho informado: $edgeExe"
    }
}
else {
    $edgeExe = Find-MicrosoftEdge
    if (-not $edgeExe) {
        throw @'
Microsoft Edge não foi localizado.
Instale o Edge ou informe o caminho com -EdgePath, por exemplo:
  -EdgePath "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
'@
    }
}

$pdfDirectory = [System.IO.Path]::GetDirectoryName($pdfFullPath)
if ([string]::IsNullOrWhiteSpace($pdfDirectory)) {
    $pdfDirectory = (Get-Location).ProviderPath
}
if (-not (Test-Path -LiteralPath $pdfDirectory -PathType Container)) {
    [System.IO.Directory]::CreateDirectory($pdfDirectory) | Out-Null
}

# -----------------------------------------------------------------------------
# Preparação dos artefatos temporários
# -----------------------------------------------------------------------------

$runId = [guid]::NewGuid().ToString('N')
$profileDir = Join-Path ([System.IO.Path]::GetTempPath()) "semusa-edge-$runId"
$tempPdf = Join-Path $pdfDirectory ".semusa-pdf-$runId.pdf"
$htmlUri = [System.Uri]::new($htmlFullPath).AbsoluteUri

[System.IO.Directory]::CreateDirectory($profileDir) | Out-Null

$edgeArgs = @(
    '--headless'
    '--disable-gpu'
    '--no-pdf-header-footer'
    "--user-data-dir=$profileDir"
    "--print-to-pdf=$tempPdf"
    '--no-first-run'
    '--no-default-browser-check'
    '--disable-extensions'
    '--disable-background-networking'
    '--disable-sync'
    '--metrics-recording-only'
    '--mute-audio'
    '--hide-scrollbars'
    '--run-all-compositor-stages-before-draw'
    $htmlUri
)

Write-Host "Edge: $edgeExe" -ForegroundColor DarkGray
Write-Host "HTML: $htmlFullPath" -ForegroundColor DarkGray
Write-Host "PDF:  $pdfFullPath" -ForegroundColor DarkGray
Write-Host 'Gerando PDF...' -ForegroundColor Cyan

# -----------------------------------------------------------------------------
# Execução do Edge headless
# -----------------------------------------------------------------------------

$edgeExitCode = $null
$edgeOutput = ''

try {
    # stderr do Edge é capturado; não deve interromper o script por conter apenas
    # mensagens informativas como "bytes written to file".
    $previousErrorActionPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $edgeOutput = & $edgeExe @edgeArgs 2>&1 | Out-String
        $edgeExitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previousErrorActionPreference
    }

    if (-not (Test-PdfFile -Path $tempPdf)) {
        $details = $edgeOutput.Trim()
        if ([string]::IsNullOrWhiteSpace($details)) {
            $details = '(o Edge não retornou mensagens)'
        }
        throw "A geração do PDF falhou. Código de saída do Edge: $edgeExitCode.`nSaída do Edge:`n$details"
    }

    if ($edgeExitCode -ne 0) {
        Write-Warning "O Edge retornou o código $edgeExitCode, mas o PDF foi gerado e validado. Prosseguindo."
    }

    # Publica o resultado somente depois da validação.
    if (Test-Path -LiteralPath $pdfFullPath -PathType Leaf) {
        Remove-Item -LiteralPath $pdfFullPath -Force
    }
    [System.IO.File]::Move($tempPdf, $pdfFullPath)

    $pdfItem = Get-Item -LiteralPath $pdfFullPath
    $pageCount = Get-PdfPageCountEstimate -Path $pdfFullPath

    Write-Host ("PDF gerado com sucesso: {0} ({1:N1} KB)" -f $pdfFullPath, ($pdfItem.Length / 1KB)) -ForegroundColor Green
    if ($pageCount) {
        Write-Host "Páginas detectadas: $pageCount" -ForegroundColor Green
    }

    if ($Abrir) {
        Start-Process -FilePath $pdfFullPath | Out-Null
    }

    [PSCustomObject]@{
        HtmlEntrada   = $htmlFullPath
        PdfSaida      = $pdfFullPath
        TamanhoBytes  = $pdfItem.Length
        Paginas       = $pageCount
        Edge          = $edgeExe
        CodigoSaida   = $edgeExitCode
    }
}
finally {
    if (Test-Path -LiteralPath $tempPdf -PathType Leaf) {
        Remove-Item -LiteralPath $tempPdf -Force -ErrorAction SilentlyContinue
    }
    if (Test-Path -LiteralPath $profileDir -PathType Container) {
        Remove-Item -LiteralPath $profileDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
