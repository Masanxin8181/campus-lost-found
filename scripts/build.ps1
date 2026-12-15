<#
.SYNOPSIS
    编译校园失物招领平台（命令行备用方式；Eclipse 中直接 Project > Build Project 即可）。

.DESCRIPTION
    1. 用 javac 把 src 下的源码编译到 WebContent\WEB-INF\classes（字节码级别 11）；
    2. 把 src 下的非 .java 资源（*.xml / *.properties）按相对路径复制到 classes；
    3. 使用 -War 参数时额外打包成 dist\lostfound.war。

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File scripts\build.ps1
    powershell -ExecutionPolicy Bypass -File scripts\build.ps1 -Clean -War
#>
param(
    [switch]$Clean,
    [switch]$War
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

$srcDir     = Join-Path $ProjectRoot "src"
$webDir     = Join-Path $ProjectRoot "WebContent"
$libDir     = Join-Path $webDir "WEB-INF\lib"
$compileLibDir = Join-Path $ProjectRoot "lib-compile"
$classesDir = Join-Path $webDir "WEB-INF\classes"
$distDir    = Join-Path $ProjectRoot "dist"

Write-Host "==> 项目根目录：$ProjectRoot"

if ($Clean -and (Test-Path $classesDir)) {
    Write-Host "==> 清理旧的 classes"
    $trash = Join-Path $env:TEMP ("lostfound-classes-" + (Get-Date -Format "yyyyMMddHHmmss"))
    Move-Item -LiteralPath $classesDir -Destination $trash -Force
}
New-Item -ItemType Directory -Force -Path $classesDir | Out-Null

$jars = @()
if (Test-Path $libDir) { $jars += Get-ChildItem (Join-Path $libDir "*.jar") }
if (Test-Path $compileLibDir) { $jars += Get-ChildItem (Join-Path $compileLibDir "*.jar") }
if ($jars.Count -eq 0) { throw "没有找到依赖 jar，请确认 WebContent\WEB-INF\lib 目录" }
$classpath = ($jars | ForEach-Object { $_.FullName }) -join ';'

$sources = @(Get-ChildItem -Recurse -Path $srcDir -Filter *.java | ForEach-Object { $_.FullName })
if ($sources.Count -eq 0) { throw "没有找到 Java 源文件：$srcDir" }
Write-Host "==> 依赖 jar：$($jars.Count) 个；源文件：$($sources.Count) 个"

$javac = "javac"
if ($env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME "bin\javac.exe"))) {
    $javac = Join-Path $env:JAVA_HOME "bin\javac.exe"
}

Write-Host "==> 开始编译（javac --release 11 -encoding UTF-8）"
& $javac -encoding UTF-8 --release 11 -nowarn -d $classesDir -cp $classpath $sources
if ($LASTEXITCODE -ne 0) { throw "编译失败，退出码 $LASTEXITCODE" }

Write-Host "==> 复制配置文件"
Get-ChildItem -Recurse -Path $srcDir -File |
    Where-Object { $_.Extension -ne ".java" -and $_.Extension -ne ".class" } |
    ForEach-Object {
        $rel = $_.FullName.Substring($srcDir.Length).TrimStart('\')
        $dest = Join-Path $classesDir $rel
        New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
        Copy-Item -LiteralPath $_.FullName -Destination $dest -Force
    }

$classCount = (Get-ChildItem -Recurse -Path $classesDir -Filter *.class).Count
Write-Host "==> 编译完成：生成 $classCount 个 class 文件"

if ($War) {
    if (Test-Path $distDir) {
        $trashDist = Join-Path $env:TEMP ("lostfound-dist-" + (Get-Date -Format "yyyyMMddHHmmss"))
        Move-Item -LiteralPath $distDir -Destination $trashDist -Force
    }
    New-Item -ItemType Directory -Force -Path $distDir | Out-Null
    $staging = Join-Path $distDir "lostfound"
    Copy-Item -Path $webDir -Destination $staging -Recurse -Force
    $warFile = Join-Path $distDir "lostfound.war"
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::CreateFromDirectory($staging, $warFile)
    Move-Item -LiteralPath $staging -Destination (Join-Path $env:TEMP ("lostfound-staging-" + (Get-Date -Format "yyyyMMddHHmmss"))) -Force
    Write-Host "==> 已打包：$warFile"
}

Write-Host "==> 构建成功"