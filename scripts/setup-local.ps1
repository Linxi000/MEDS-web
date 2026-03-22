$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

function Add-RubyInstallerToPath {
    $candidateBins = @()

    $candidateBins += Get-ChildItem "C:\Ruby*\bin" -Directory -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName
    $candidateBins += Get-ChildItem "$env:LOCALAPPDATA\Programs\Ruby*\bin" -Directory -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName

    $rubyBin = $candidateBins |
        Sort-Object -Descending |
        Select-Object -First 1

    if ($rubyBin) {
        $env:Path = "$rubyBin;$env:Path"
    }
}

function Require-Command {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name,
        [string]$InstallHint
    )

    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Missing required command '$Name'. $InstallHint"
    }
}

$repoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $repoRoot

if (-not (Get-Command "ruby" -ErrorAction SilentlyContinue)) {
    Add-RubyInstallerToPath
}

Require-Command -Name "ruby" -InstallHint "Install RubyInstaller 3.2.x first, then reopen PowerShell."

if (-not (Get-Command "bundle" -ErrorAction SilentlyContinue)) {
    Write-Host "Bundler not found. Installing bundler for the current Ruby..." -ForegroundColor Yellow
    gem install bundler
}

bundle config set --local path "vendor/bundle"
bundle install

Write-Host ""
Write-Host "Local Jekyll dependencies are ready." -ForegroundColor Green
Write-Host "Start the preview server with:" -ForegroundColor Green
Write-Host "  powershell -ExecutionPolicy Bypass -File scripts/serve-local.ps1" -ForegroundColor Cyan
