<#
.SYNOPSIS
    启动 Tomcat（使用工作区内的 run\ 作为 CATALINA_BASE）。

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File scripts\start.ps1
#>
param(
    [string]$TomcatHome = $env:CATALINA_HOME
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$base = Join-Path $ProjectRoot "run"

if (-not (Test-Path (Join-Path $base "conf\server.xml"))) {
    Write-Host "==> 首次运行，先执行 deploy.ps1" -ForegroundColor Yellow
    & (Join-Path $PSScriptRoot "deploy.ps1")
}

if (-not $TomcatHome -or -not (Test-Path (Join-Path $TomcatHome "bin\catalina.bat"))) {
    $TomcatHome = $null
    foreach ($path in @("C:\Program Files\Apache Software Foundation\Tomcat 9.0",
                        "C:\Program Files\Apache Software Foundation\Tomcat 10.1",
                        "D:\tomcat")) {
        if (Test-Path (Join-Path $path "bin\catalina.bat")) { $TomcatHome = $path; break }
    }
}
if (-not $TomcatHome) { throw "找不到 Tomcat，请设置 CATALINA_HOME" }

$env:CATALINA_HOME = (Resolve-Path $TomcatHome).Path
$env:CATALINA_BASE = $base
if (-not $env:JAVA_HOME -or -not (Test-Path (Join-Path $env:JAVA_HOME "bin\java.exe"))) {
    throw "没有设置 JAVA_HOME，请在系统环境变量里配置 JDK 目录"
}

$pidFile = Join-Path $base "tomcat.pid"
if (Test-Path $pidFile) {
    $oldPid = (Get-Content $pidFile -Raw).Trim()
    $proc = Get-Process -Id $oldPid -ErrorAction SilentlyContinue
    if ($proc) {
        Write-Host "==> Tomcat 已经在运行（PID $oldPid），如需重启请先执行 stop.ps1" -ForegroundColor Yellow
        return
    }
    Remove-Item $pidFile -Force
}

Write-Host "==> CATALINA_HOME = $env:CATALINA_HOME"
Write-Host "==> CATALINA_BASE = $env:CATALINA_BASE"

$outLog = Join-Path $base "logs\console.out"
$errLog = Join-Path $base "logs\console.err"
$process = Start-Process -FilePath "cmd.exe" `
    -ArgumentList "/c", "`"$(Join-Path $env:CATALINA_HOME 'bin\catalina.bat')`" run" `
    -WindowStyle Hidden -PassThru `
    -RedirectStandardOutput $outLog -RedirectStandardError $errLog `
    -WorkingDirectory $base

Set-Content -Path $pidFile -Value $process.Id -Encoding ascii
Write-Host "==> Tomcat 启动中，进程 PID $($process.Id)，日志：$outLog"

# ---- 等端口可用后，记录真正的 java 进程 PID（cmd.exe 的子进程） ----
$port = 8090
if (Test-Path (Join-Path $base "conf\server.xml")) {
    $m = Select-String -Path (Join-Path $base "conf\server.xml") -Pattern 'port="(\d+)"\s+protocol="HTTP/1\.1"'
    if ($m) { $port = [int]$m.Matches[0].Groups[1].Value }
}

for ($i = 1; $i -le 40; $i++) {
    Start-Sleep -Milliseconds 800
    if (Test-NetConnection -ComputerName 127.0.0.1 -Port $port -WarningAction SilentlyContinue -InformationLevel Quiet) {
        try {
            $child = Get-CimInstance Win32_Process -Filter "ParentProcessId=$($process.Id) AND Name='java.exe'" -ErrorAction Stop
            if ($child) { Set-Content -Path $pidFile -Value $child.ProcessId -Encoding ascii }
        } catch {
            # 没有权限查询进程信息时忽略，pid 文件保留 cmd.exe 的 PID
        }
        Write-Host ""
        Write-Host "==> 启动成功！访问地址：http://localhost:$port/lostfound/" -ForegroundColor Green
        Write-Host "    后台入口：http://localhost:$port/lostfound/admin/index（admin / admin123）" -ForegroundColor Green
        return
    }
    if ($process.HasExited) {
        Write-Host "==> Tomcat 进程已退出，请查看日志：$outLog" -ForegroundColor Red
        Get-Content $outLog -Tail 30
        return
    }
}

Write-Host "==> 等待超时，请查看日志：$outLog" -ForegroundColor Yellow
Get-Content $outLog -Tail 40
