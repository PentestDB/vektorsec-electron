@echo off
setlocal
rem Rebuild VektorSec-1.2.8-trial-linux-x64.tar.gz from 18 parts (20 MiB each).
rem Run this file from inside the folder that holds all the parts.
copy /b VektorSec-1.2.8-trial-linux-x64.tar.gz.001+VektorSec-1.2.8-trial-linux-x64.tar.gz.002+VektorSec-1.2.8-trial-linux-x64.tar.gz.003+VektorSec-1.2.8-trial-linux-x64.tar.gz.004+VektorSec-1.2.8-trial-linux-x64.tar.gz.005+VektorSec-1.2.8-trial-linux-x64.tar.gz.006+VektorSec-1.2.8-trial-linux-x64.tar.gz.007+VektorSec-1.2.8-trial-linux-x64.tar.gz.008+VektorSec-1.2.8-trial-linux-x64.tar.gz.009+VektorSec-1.2.8-trial-linux-x64.tar.gz.010+VektorSec-1.2.8-trial-linux-x64.tar.gz.011+VektorSec-1.2.8-trial-linux-x64.tar.gz.012+VektorSec-1.2.8-trial-linux-x64.tar.gz.013+VektorSec-1.2.8-trial-linux-x64.tar.gz.014+VektorSec-1.2.8-trial-linux-x64.tar.gz.015+VektorSec-1.2.8-trial-linux-x64.tar.gz.016+VektorSec-1.2.8-trial-linux-x64.tar.gz.017+VektorSec-1.2.8-trial-linux-x64.tar.gz.018 "VektorSec-1.2.8-trial-linux-x64.tar.gz"
echo.
echo Done. Verifying SHA-256 ...
certutil -hashfile "VektorSec-1.2.8-trial-linux-x64.tar.gz" SHA256
echo Expected: 98801D5F88F907A7AEEF21FFC58E855755EFE4AFE01C222F5960C0042D2FAF8A
pause
