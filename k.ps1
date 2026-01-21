# Wrapper script to run kubectl without adding it to PATH manually
$kubectlPath = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\Kubernetes.kubectl_Microsoft.Winget.Source_8wekyb3d8bbwe\kubectl.exe"

if (-not (Test-Path $kubectlPath)) {
    Write-Error "kubectl not found at expected location: $kubectlPath"
    exit 1
}

& $kubectlPath $args
