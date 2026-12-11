@echo off
rem SparkDAW portable launcher installed by Inno Setup.
rem Adds only process-local paths; no registry or system PATH changes.
set "ROOT=%~dp0"
set "PATH=%ROOT%runtime;%ROOT%lib\sparkdaw9;%PATH%"
set "ARDOUR_DATA_PATH=%ROOT%share\sparkdaw9"
set "ARDOUR_CONFIG_PATH=%ROOT%share\sparkdaw9"
set "ARDOUR_DLL_PATH=%ROOT%lib\sparkdaw9"
set "VAMP_PATH=%ROOT%lib\sparkdaw9\vamp"
set "HOME=%APPDATA%\SparkDAW"
set "XDG_CONFIG_HOME=%APPDATA%\SparkDAW\config"
if not exist "%HOME%" mkdir "%HOME%"
if not exist "%XDG_CONFIG_HOME%" mkdir "%XDG_CONFIG_HOME%"
start "" "%ROOT%lib\sparkdaw9\sparkdaw-9.10.0.exe" %*
