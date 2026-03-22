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

Require-Command -Name "ruby" -InstallHint "Install RubyInstaller 3.2.x and run scripts/setup-local.ps1 first."
Require-Command -Name "bundle" -InstallHint "Run scripts/setup-local.ps1 first."

$bundleConfig = Join-Path $repoRoot ".bundle\config"
if (-not (Test-Path $bundleConfig)) {
    throw "Bundler is not configured for this repository. Run scripts/setup-local.ps1 first."
}

bundle exec jekyll serve --livereload --host localhost --port 4000
