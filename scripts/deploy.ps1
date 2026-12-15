<#
.SYNOPSIS
    准备一个工作区内的 Tomcat 运行环境（不需要管理员权限，也不改动已安装的 Tomcat）。

.DESCRIPTION
    1. 在项目下创建 run\ 作为 CATALINA_BASE，首次运行时从已安装的 Tomcat 复制 conf；
    2. 把 HTTP 端口改成 8090（8080 已被其它程序占用），避免与本机其它服务冲突；
    3. 生成 conf\Catalina\localhost\lostfound.xml，把本项目 WebContent 目录注册成 /lostfound 应用。

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File scripts\deploy.ps1
#>
param(
    [string]$TomcatHome = $env:CATALINA_HOME,
    [int]$HttpPort = 8090,
    [int]$ShutdownPort = 8005
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot

# ---- 自动探测 Tomcat 安装位置 ----
if (-not $TomcatHome -or -not (Test-Path (Join-Path $TomcatHome "bin\catalina.bat"))) {
    $candidates = @(
        "C:\Program Files\Apache Software Foundation\Tomcat 9.0",
        "C:\Program Files\Apache Software Foundation\Tomcat 10.1",
        "C:\Program Files\Apache Software Foundation\Tomcat 10.0",
        "C:\apache-tomcat-9.0",
        "D:\apache-tomcat-9.0",
        "D:\tomcat"
    )
    $TomcatHome = $null
    foreach ($path in $candidates) {
        if (Test-Path (Join-Path $path "bin\catalina.bat")) {
            $TomcatHome = $path
            break
        }
    }
}
if (-not $TomcatHome) {
    throw "没有找到 Tomcat。请先安装 Tomcat 9，或设置环境变量 CATALINA_HOME 指向 Tomcat 目录。"
}
$TomcatHome = (Resolve-Path $TomcatHome).Path
Write-Host "==> Tomcat 安装目录：$TomcatHome"

$base = Join-Path $ProjectRoot "run"
$confDir = Join-Path $base "conf"
$contextDir = Join-Path $confDir "Catalina\localhost"
$webDir = Join-Path $ProjectRoot "WebContent"

foreach ($dir in @($base, (Join-Path $base "logs"), (Join-Path $base "temp"),
                  (Join-Path $base "webapps"), (Join-Path $base "work"), $contextDir)) {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}

# ---- 复制 conf（仅首次） ----
if (-not (Test-Path (Join-Path $confDir "server.xml"))) {
    Write-Host "==> 复制 Tomcat conf 到 run\conf"
    Copy-Item -Path (Join-Path $TomcatHome "conf\*") -Destination $confDir -Recurse -Force
} else {
    Write-Host "==> run\conf 已存在，跳过复制"
}

# ---- 调整端口 ----
$serverXml = Join-Path $confDir "server.xml"
$content = Get-Content -Path $serverXml -Raw -Encoding UTF8
$content = [regex]::Replace($content, 'port="8080"\s+protocol="HTTP/1\.1"',
    ('port="{0}" protocol="HTTP/1.1"' -f $HttpPort))
$content = [regex]::Replace($content, '<Server port="8005"', ('<Server port="{0}"' -f $ShutdownPort))
$content = [regex]::Replace($content, 'port="8005"\s+shutdown', ('port="{0}" shutdown' -f $ShutdownPort))
Set-Content -Path $serverXml -Value $content -Encoding UTF8
Write-Host "==> HTTP 端口设置为 $HttpPort"

# ---- 应用上下文：直接指向项目 web 目录，改 JSP/CSS 立即生效 ----
$contextFile = Join-Path $contextDir "lostfound.xml"
$contextXml = @"
<?xml version="1.0" encoding="UTF-8"?>
<!-- 由 scripts\deploy.ps1 自动生成 -->
<Context docBase="$webDir" reloadable="true" />
"@
Set-Content -Path $contextFile -Value $contextXml -Encoding UTF8
Write-Host "==> 应用上下文：$contextFile"
Write-Host "    docBase = $webDir"

Write-Host ""
Write-Host "环境准备完成。启动：scripts\start.ps1   停止：scripts\stop.ps1" -ForegroundColor Green
Write-Host "访问地址：http://localhost:$HttpPort/lostfound/" -ForegroundColor Green
