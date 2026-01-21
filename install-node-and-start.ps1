# Install latest Node.js LTS (Windows x64) and show next steps
# Run this script as Administrator.

# Ensure running as admin
if(-not ([bool]([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator))) {
    Write-Warning "Please run this script as Administrator (Right-click → Run with PowerShell)."
    exit 1
}

# If node already installed, exit
if (Get-Command node -ErrorAction SilentlyContinue) {
    Write-Output "Node is already installed: $(node -v)"
    exit 0
}

Write-Output "Fetching Node.js release index..."
$index = Invoke-RestMethod 'https://nodejs.org/dist/index.json'
$latestLTS = ($index | Where-Object { $_.lts } | Select-Object -First 1)
if (-not $latestLTS) { Write-Error "Could not find an LTS release from nodejs.org"; exit 1 }
$version = $latestLTS.version
$filename = "node-$($version)-x64.msi"
$url = "https://nodejs.org/dist/$version/$filename"
$dest = Join-Path $env:TEMP $filename

Write-Output "Downloading $url to $dest ..."
Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing

Write-Output "Installing Node.js silently... (this may take a minute)"
Start-Process -FilePath "msiexec.exe" -ArgumentList "/i `"$dest`" /qn /norestart" -Wait -NoNewWindow

Write-Output "Installation finished. Cleaning up..."
Remove-Item $dest -Force -ErrorAction SilentlyContinue

$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
Write-Output "Done. Open a NEW PowerShell window and run the following to start the dashboard:" 
Write-Output "cd \"$projectDir\""
Write-Output "npm install"
Write-Output "npm start"
