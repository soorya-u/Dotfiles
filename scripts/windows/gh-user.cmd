@echo off
rem Prints the active gh account without starting gh, to keep the prompt fast.
for /f "tokens=2" %%u in ('findstr /r /c:"^    user:" "%APPDATA%\GitHub CLI\hosts.yml" 2^>nul') do (
  echo %%u
  exit /b
)
