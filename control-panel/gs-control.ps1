# GS Pulse / GS Flush / GS Throttle — narzędzie pomocnicze dla procesów GS BROWSER na Windowsie
param(
    [ValidateSet("status", "flush", "throttle-low", "throttle-normal")]
    [string]$Action = "status"
)

$procs = Get-Process -Name "firefox", "GS-Browser" -ErrorAction SilentlyContinue

if (-not $procs) {
    Write-Host "Brak uruchomionych procesów GS BROWSER."
    exit 0
}

switch ($Action) {
    "status" {
        $procs | Select-Object Id, ProcessName, PriorityClass, @{Name="RAM_MB";Expression={[math]::Round($_.WorkingSet64 / 1MB, 1)}} | Format-Table -AutoSize
    }
    "flush" {
        # wymuszenie opróżnienia working setu (GS Flush)
        $sig = @"
using System;
using System.Runtime.InteropServices;
public class GsMem {
  [DllImport("psapi.dll")]
  public static extern bool EmptyWorkingSet(IntPtr hProcess);
}
"@
        Add-Type -TypeDefinition $sig -ErrorAction SilentlyContinue
        foreach ($p in $procs) {
            try { [GsMem]::EmptyWorkingSet($p.Handle) | Out-Null } catch {}
        }
        Write-Host "Wykonano GS Flush dla $($procs.Count) procesów."
    }
    "throttle-low" {
        # GS Throttle: obniżenie priorytetu procesów przeglądarki
        foreach ($p in $procs) {
            try { $p.PriorityClass = [System.Diagnostics.ProcessPriorityClass]::BelowNormal } catch {}
        }
        Write-Host "Ustawiono BelowNormal (GS Throttle) dla procesów przeglądarki."
    }
    "throttle-normal" {
        foreach ($p in $procs) {
            try { $p.PriorityClass = [System.Diagnostics.ProcessPriorityClass]::Normal } catch {}
        }
        Write-Host "Przywrócono Normal dla procesów przeglądarki."
    }
}
