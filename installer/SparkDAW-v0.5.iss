; SparkDAW installer - Inno Setup 6
; Per-user install, no admin rights required.

[Setup]
AppName=SparkDAW
AppVersion=0.5
AppPublisher=NTGitFiles
AppPublisherURL=https://github.com/NTGitfiles/SparkDAW
DefaultDirName={userpf}\SparkDAW
DefaultGroupName=SparkDAW
OutputDir=..\build
OutputBaseFilename=SparkDAW-v0.5-setup
SetupIconFile=..\src\gtk2_ardour\icons\SparkDAW.ico
UninstallDisplayIcon={app}\lib\sparkdaw9\sparkdaw-9.10.0.exe
Compression=lzma2/max
SolidCompression=yes
PrivilegesRequired=lowest
DisableProgramGroupPage=yes
WizardStyle=modern

[Files]
Source: "..\build\sparkdaw\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "SparkDAW.cmd"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\SparkDAW"; Filename: "{app}\SparkDAW.cmd"; IconFilename: "{app}\lib\sparkdaw9\sparkdaw-9.10.0.exe"
Name: "{userdesktop}\SparkDAW"; Filename: "{app}\SparkDAW.cmd"; IconFilename: "{app}\lib\sparkdaw9\sparkdaw-9.10.0.exe"

[Run]
Filename: "{app}\SparkDAW.cmd"; Description: "Launch SparkDAW"; Flags: nowait postinstall skipifsilent
