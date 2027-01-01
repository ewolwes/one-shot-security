@echo off
rem One Shot Security: Windows'ta cift tiklayarak kurulum. Git for Windows gerekir.
setlocal
set "BASH="
if exist "%ProgramFiles%\Git\bin\bash.exe" set "BASH=%ProgramFiles%\Git\bin\bash.exe"
if not defined BASH if exist "%LocalAppData%\Programs\Git\bin\bash.exe" set "BASH=%LocalAppData%\Programs\Git\bin\bash.exe"
if not defined BASH (
  echo Git for Windows bulunamadi. Once https://git-scm.com/download/win adresinden kurun.
  if not defined CI pause
  exit /b 1
)
"%BASH%" "%~dp0install.sh" %*
set "RC=%ERRORLEVEL%"
if not defined CI pause
exit /b %RC%
