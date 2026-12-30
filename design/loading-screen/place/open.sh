# Rebuilds the test place and reopens only its own Studio window.
cd "$(dirname "$0")" && ~/.ember/tools/rojo-rbx_rojo/7.8.1/rojo.exe build . -o mockup.rbxl &&
powershell -NoProfile -Command "Get-Process RobloxStudioBeta | Where-Object {\$_.MainWindowTitle -like '*loading-screen*mockup.rbxl*'} | Stop-Process -Force; Start-Sleep 2; Remove-Item mockup.rbxl.lock -ErrorAction SilentlyContinue; Start-Process '$(cygpath -w "$PWD/mockup.rbxl")'"
