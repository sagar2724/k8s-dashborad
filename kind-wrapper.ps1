# Wrapper script to run kind without adding it to PATH manually
$kindPath = "C:\Users\sagar\AppData\Local\Microsoft\WinGet\Packages\Kubernetes.kind_Microsoft.Winget.Source_8wekyb3d8bbwe\kind.exe"

if (-not (Test-Path $kindPath)) {
    Write-Error "kind not found at expected location: $kindPath"
    exit 1
}

& $kindPath $args
