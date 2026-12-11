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

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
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

pause
