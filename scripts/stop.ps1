<#
.SYNOPSIS
    停止由 start.ps1 启动的 Tomcat。
#>
param(
    [string]$TomcatHome = $env:CATALINA_HOME
)

$ErrorActionPreference = "Continue"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$base = Join-Path $ProjectRoot "run"
$pidFile = Join-Path $base "tomcat.pid"

if (-not $TomcatHome -or -not (Test-Path (Join-Path $TomcatHome "bin\catalina.bat"))) {
    foreach ($path in @("C:\Program Files\Apache Software Foundation\Tomcat 9.0",
                        "C:\Program Files\Apache Software Foundation\Tomcat 10.1",
                        "D:\tomcat")) {
        if (Test-Path (Join-Path $path "bin\catalina.bat")) { $TomcatHome = $path; break }
    }
}

# ---- 1. 先尝试优雅停止（通过 shutdown 端口） ----
if ($TomcatHome) {
    $env:CATALINA_HOME = (Resolve-Path $TomcatHome).Path
    $env:CATALINA_BASE = $base
    Write-Host "==> 尝试优雅停止 Tomcat ..."
    & cmd.exe /c "`"$(Join-Path $env:CATALINA_HOME 'bin\catalina.bat')`" stop 5 -force" 2>&1 | Out-Null
    Start-Sleep -Seconds 3
}

# ---- 2. 进程仍在就强制结束 ----
if (Test-Path $pidFile) {
    $tomcatPid = (Get-Content $pidFile -Raw).Trim()
    $proc = Get-Process -Id $tomcatPid -ErrorAction SilentlyContinue
    if ($proc) {
        Stop-Process -Id $tomcatPid -Force -ErrorAction SilentlyContinue
        Write-Host "==> 已强制结束进程 PID $tomcatPid"
    }
    Remove-Item $pidFile -Force -ErrorAction SilentlyContinue
} else {
    Write-Host "==> 没有找到 tomcat.pid"
}

# ---- 3. 确认端口已释放 ----
Start-Sleep -Seconds 1
$still = Test-NetConnection -ComputerName 127.0.0.1 -Port 8090 -WarningAction SilentlyContinue -InformationLevel Quiet
if ($still) {
    Write-Host "==> 8090 端口仍被占用，请手动检查 java 进程" -ForegroundColor Yellow
} else {
    Write-Host "==> Tomcat 已停止" -ForegroundColor Green
}
