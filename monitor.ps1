# Kubernetes CrashLoopBackOff Monitor
# Usage: ./monitor.ps1 [interval_seconds]
# Default interval: 5 seconds

param (
    [int]$Interval = 5
)

$Host.UI.RawUI.WindowTitle = "K8s Pod Status"

function Show-CrashLoopPods {
    Clear-Host
    Write-Host "🚨 Kubernetes Pod Status" -ForegroundColor Red
    Write-Host "Checking for pods in CrashLoopBackOff... (Updated every $Interval seconds)" -ForegroundColor Gray
    Write-Host "Press Ctrl+C to stop."
    Write-Host ""

    try {
        # Get all pods with CrashLoopBackOff status
        # We look for pods where any container status has waiting reason 'CrashLoopBackOff'
        $pods = kubectl get pods --all-namespaces -o json | ConvertFrom-Json
        
        $crashLoopPods = @()
        
        foreach ($pod in $pods.items) {
            $statuses = $pod.status.containerStatuses
            if ($null -ne $statuses) {
                foreach ($status in $statuses) {
                    if ($status.state.waiting.reason -eq "CrashLoopBackOff" -or $status.state.terminated.reason -eq "Error") {
                        $crashLoopPods += [PSCustomObject]@{
                            Namespace = $pod.metadata.namespace
                            Name      = $pod.metadata.name
                            Restarts  = $status.restartCount
                            State     = if ($status.state.waiting.reason) { $status.state.waiting.reason } else { $status.state.terminated.reason }
                            Message   = $status.state.waiting.message
                        }
                        break # Found one crashing container in this pod, no need to check others
                    }
                }
            }
        }

        if ($crashLoopPods.Count -gt 0) {
            $crashLoopPods | Format-Table -AutoSize
        } else {
            Write-Host "✅ No pods in CrashLoopBackOff state found!" -ForegroundColor Green
        }
    }
    catch {
        Write-Host "Error running kubectl. Please ensure kubectl is installed and configured." -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor DarkRed
    }
}

while ($true) {
    Show-CrashLoopPods
    Start-Sleep -Seconds $Interval
}
