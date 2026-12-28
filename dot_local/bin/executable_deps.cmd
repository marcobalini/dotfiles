@echo off
setlocal

if "%~1"=="" goto usage
if not exist "%~1" echo '%~1' not found! && goto error
set FILE="%~1"

set LIMIT=
if "%~2"=="" goto checkprg
for /f "delims=0123456789" %%a in ("%~2") do echo Invalid export limit '%~2'! && goto error
set LIMIT=0
for /f "tokens=* delims=0" %%a in ("%~2") do if not "%%a"=="" set LIMIT=%%a

:checkprg
set PRG=dumpbin.exe
%PRG% >NUL 2>&1
if errorlevel 9009 echo %PRG% is not in PATH! && goto error

if "%LIMIT%"=="0" (
  %PRG% /nologo /dependents %FILE%
  goto :eof
)
if not defined LIMIT set LIMIT=0

%PRG% /nologo /dependents /exports %FILE% | powershell -NoProfile -Command "$n=%LIMIT%;$e=$false;$s=$false;$r=[Collections.Generic.List[string]]::new();function f{$x=@($r|Sort-Object{[uint32](-split $_)[0]});if($n -gt 0 -and $x.Count -gt $n){$x|Select-Object -First $n;'  ... ('+($x.Count-$n)+' more)'}else{$x};$r.Clear()};foreach($l in $input){if($l -match '^\s+ordinal\s+hint\s+RVA\s+name\s*$'){$e=$true;$s=$false;$l}elseif($e -and $l -match '^\s*$'){if($s){f;$e=$false};$l}elseif($e -and $l -match '^\s+\d+\s+'){$s=$true;$r.Add($l)}else{if($e){f;$e=$false};$l}};if($e){f}"
goto :eof

:usage
echo usage: %~nx0 'path to .exe or .dll' [max exports (0 = none)]

:error
exit /b 1
