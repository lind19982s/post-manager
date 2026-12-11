@echo off
title REAPI Studio PRO
color 0A
echo.
echo   =============================================
echo     REAPI Studio PRO - Serveri Lokal
echo   =============================================
echo.
echo   Duke startuar serverin...
echo   Mos e mbyll kete dritare derisa perdor REAPI Studio!
echo.

:: Try powershell with full path
if exist "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" (
  "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -Command ^
    "$port=8888;" ^
    "$root='%~dp0'.TrimEnd('\');" ^
    "$http=[System.Net.HttpListener]::new();" ^
    "$http.Prefixes.Add('http://localhost:'+$port+'/');" ^
    "try{$http.Start()}catch{" ^
    "  $port=9999;" ^
    "  $http.Close();" ^
    "  $http=[System.Net.HttpListener]::new();" ^
    "  $http.Prefixes.Add('http://localhost:'+$port+'/');" ^
    "  $http.Start();" ^
    "};" ^
    "Start-Process('http://localhost:'+$port+'/reapi-studio.html');" ^
    "Write-Host '';" ^
    "Write-Host '  Server aktiv: http://localhost:'$port'/';" ^
    "Write-Host '  REAPI Studio u hap ne browser!';" ^
    "Write-Host '';" ^
    "Write-Host '  Shtype Ctrl+C per ta ndaluar.';" ^
    "Write-Host '';" ^
    "$mime=@{'.html'='text/html;charset=utf-8';'.js'='text/javascript';'.css'='text/css';'.json'='application/json';'.png'='image/png';'.jpg'='image/jpeg';'.gif'='image/gif';'.svg'='image/svg+xml';'.mp4'='video/mp4';'.webm'='video/webm';'.mp3'='audio/mpeg';'.wav'='audio/wav'};" ^
    "while($http.IsListening){" ^
    "  $ctx=$http.GetContext();" ^
    "  $lp=$ctx.Request.Url.LocalPath.TrimStart('/');" ^
    "  if(-not $lp){$lp='reapi-studio.html'};" ^
    "  $fp=Join-Path $root $lp;" ^
    "  if(Test-Path $fp -PathType Leaf){" ^
    "    $bytes=[IO.File]::ReadAllBytes($fp);" ^
    "    $ext=[IO.Path]::GetExtension($fp).ToLower();" ^
    "    $ctx.Response.ContentType=if($mime.ContainsKey($ext)){$mime[$ext]}else{'application/octet-stream'};" ^
    "    $ctx.Response.ContentLength64=$bytes.Length;" ^
    "    $ctx.Response.OutputStream.Write($bytes,0,$bytes.Length);" ^
    "  }else{$ctx.Response.StatusCode=404};" ^
    "  $ctx.Response.Close();" ^
    "}"
  goto :end
)

:: Try pwsh (PowerShell 7)
where pwsh >nul 2>&1
if %errorlevel%==0 (
  pwsh -NoProfile -ExecutionPolicy Bypass -Command ^
    "$port=8888;$root='%~dp0'.TrimEnd('\');$http=[System.Net.HttpListener]::new();$http.Prefixes.Add('http://localhost:'+$port+'/');try{$http.Start()}catch{$port=9999;$http.Close();$http=[System.Net.HttpListener]::new();$http.Prefixes.Add('http://localhost:'+$port+'/');$http.Start()};Start-Process('http://localhost:'+$port+'/reapi-studio.html');Write-Host 'Server aktiv: http://localhost:'$port'/';$mime=@{'.html'='text/html;charset=utf-8'};while($http.IsListening){$ctx=$http.GetContext();$lp=$ctx.Request.Url.LocalPath.TrimStart('/');if(-not $lp){$lp='reapi-studio.html'};$fp=Join-Path $root $lp;if(Test-Path $fp -PathType Leaf){$bytes=[IO.File]::ReadAllBytes($fp);$ctx.Response.ContentType='text/html;charset=utf-8';$ctx.Response.ContentLength64=$bytes.Length;$ctx.Response.OutputStream.Write($bytes,0,$bytes.Length)}else{$ctx.Response.StatusCode=404};$ctx.Response.Close()}"
  goto :end
)

:: Try Python
where python >nul 2>&1
if %errorlevel%==0 (
  echo   Duke perdorur Python server...
  start "" "http://localhost:8888/reapi-studio.html"
  python -m http.server 8888 --directory "%~dp0"
  goto :end
)

:: Nothing found
echo.
echo   GABIM: Nuk u gjet PowerShell, pwsh, ose Python!
echo.
echo   Zgjidhe ne nje nga keto menyra:
echo     1. Hap Windows Start ^> kerko "Windows PowerShell" ^> hape
echo        pastaj shkruaj: cd "%~dp0"
echo        pastaj: python -m http.server 8888
echo.
echo     2. Instalo Python nga python.org
echo.

:end
pause
