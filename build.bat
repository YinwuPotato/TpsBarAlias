@echo off
rem ===== TpsBarAlias 编译脚本 =====
rem 依赖：本机 JDK（Van 跑 Java 25，直接用 PATH 上的 javac）
rem 依赖：Canvas 26.4.1 API、服务端及 libraries 下的传递依赖
rem 可设置 YINWU_SERVER_ROOT，脚本将在其 Van 子目录下搜索。
chcp 65001 >nul
setlocal

set "SRCDIR=%~dp0src"
set "OUT=%~dp0build"
set JARNAME=TpsBarAlias-1.0.3.jar
set "VANROOT=%~dp0..\.."
set "API_JAR="
set "SERVER_JAR="
if defined YINWU_SERVER_ROOT set "VANROOT=%YINWU_SERVER_ROOT%\Van"
set "LIBDIR=%VANROOT%\libraries"
set "VERDIR=%VANROOT%\versions"

for /f "delims=" %%i in ('powershell -NoProfile -Command "(Get-ChildItem -LiteralPath $env:LIBDIR -Recurse -Filter 'canvas-api-*.jar' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName"') do set API_JAR=%%i
for /f "delims=" %%i in ('powershell -NoProfile -Command "(Get-ChildItem -LiteralPath $env:VERDIR -Recurse -Filter 'canvas-*.jar' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName"') do set SERVER_JAR=%%i

if not defined API_JAR (
  echo [错误] 没找到 canvas-api jar（..\..\libraries\**\canvas-api-*.jar）
  pause & exit /b 1
)
if not defined SERVER_JAR (
  echo [错误] 找不到 Canvas 服务端 JAR
  exit /b 1
)
echo API    jar: %API_JAR%
echo SERVER jar: %SERVER_JAR%

if exist "%OUT%\classes" rmdir /s /q "%OUT%\classes"
mkdir "%OUT%\classes"

set "ARGFILE=%OUT%\javac-args.txt"
set "OUTDIR=%OUT%\classes"
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; $jars=Get-ChildItem -LiteralPath $env:LIBDIR -Recurse -Filter *.jar | ForEach-Object { $_.FullName }; $cp=((@($env:API_JAR,$env:SERVER_JAR) + $jars) -join ';') -replace '\\','/'; $d=$env:OUTDIR -replace '\\','/'; $srcs=Get-ChildItem -LiteralPath $env:SRCDIR -Recurse -Filter *.java | ForEach-Object { $_.FullName -replace '\\','/' }; $d=([char]34).ToString()+$d+[char]34; $cp=([char]34).ToString()+$cp+[char]34; $srcs=@($srcs | ForEach-Object { ([char]34).ToString()+$_+[char]34 }); $l=@('-encoding','UTF-8','--release','21','-proc:none','-d',$d,'-cp',$cp) + $srcs; [System.IO.File]::WriteAllLines($env:ARGFILE,$l,(New-Object System.Text.UTF8Encoding($false)))"
if errorlevel 1 exit /b 1
javac -J-Dfile.encoding=UTF-8 "@%ARGFILE%"
if errorlevel 1 ( echo [错误] 编译失败 & pause & exit /b 1 )

copy /y "%SRCDIR%\plugin.yml" "%OUT%\classes\plugin.yml" >nul
mkdir "%OUT%\classes\META-INF"
copy /y "%~dp0LICENSE" "%OUT%\classes\META-INF\LICENSE" >nul || exit /b 1
jar --create --file "%~dp0%JARNAME%" -C "%OUT%\classes" .
if errorlevel 1 ( echo [错误] 打包失败 & pause & exit /b 1 )

echo.
echo [完成] %~dp0%JARNAME%
echo 复制到 Van\plugins\ 后重启服务器即可生效。
pause
