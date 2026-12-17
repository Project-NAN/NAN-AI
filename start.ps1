# Usage (PowerShell, from your project folder):
#   powershell -ExecutionPolicy Bypass -File .\start.ps1

$ErrorActionPreference = "Stop"
$Model    = "llama3.2"
$StartCmd = "npm run dev"   # change to e.g. "npm start" or "node index.js"

function Have($cmd) { [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }
function Refresh-Path {
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" +
                [System.Environment]::GetEnvironmentVariable("Path","User")
}

if (-not (Have winget)) {
    Write-Host "winget is required. Install 'App Installer' from the Microsoft Store." -ForegroundColor Red
    exit 1
}

# ---------- 1. Node.js ----------
Write-Host "==> Checking Node.js..."
if (Have node) {
    Write-Host "Node found: $(node -v)"
} else {
    Write-Host "Node not found. Installing..."
    winget install -e --id OpenJS.NodeJS.LTS --accept-package-agreements --accept-source-agreements
    Refresh-Path
    if (-not (Have node)) { Write-Host "Node installed. Please reopen the terminal and run this script again."; exit 0 }
}

# ---------- 2. Ollama ----------
Write-Host "==> Checking Ollama..."
if (Have ollama) {
    Write-Host "Ollama found."
} else {
    Write-Host "Ollama not found. Installing..."
    winget install -e --id Ollama.Ollama --accept-package-agreements --accept-source-agreements
    Refresh-Path
    if (-not (Have ollama)) { Write-Host "Ollama installed. Please reopen the terminal and run this script again."; exit 0 }
}

# Make sure the Ollama server is running
function Ollama-Up { try { Invoke-WebRequest http://localhost:11434 -UseBasicParsing -TimeoutSec 2 | Out-Null; $true } catch { $false } }
if (-not (Ollama-Up)) {
    Write-Host "Starting Ollama server..."
    Start-Process ollama -ArgumentList "serve" -WindowStyle Hidden
    1..20 | ForEach-Object { if (-not (Ollama-Up)) { Start-Sleep 1 } }
}

# ---------- 3. Model ----------
Write-Host "==> Preparing model: $Model"
if ((ollama list) -match "^$Model") {
    Write-Host "$Model already downloaded."
} else {
    ollama pull $Model
}

# ---------- 4. Run the project ----------
Write-Host "==> Starting your project..."
if (-not (Test-Path node_modules) -and (Test-Path package.json)) { npm install }
Invoke-Expression $StartCmd