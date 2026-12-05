; Etimokart Windows kurulum sihirbazi (Inno Setup 6). Derleme: ISCC /DSurum=1.0 paketleme\kurulum.iss
#ifndef Surum
  #define Surum "1.0"
#endif

[Setup]
AppId={{875DDC89-EC5D-4735-B489-B7BDF5657B44}
AppName=Etimokart
AppVersion={#Surum}
AppPublisher=Etimokart
DefaultDirName={autopf}\Etimokart
DefaultGroupName=Etimokart
OutputDir=..\cikti
OutputBaseFilename=Etimokart-Kurulum-{#Surum}
SetupIconFile=..\logo.ico
UninstallDisplayIcon={app}\Etimokart.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
DisableProgramGroupPage=yes

[Languages]
Name: "turkish"; MessagesFile: "compiler:Languages\Turkish.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\dist\Etimokart.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\Etimokart"; Filename: "{app}\Etimokart.exe"
Name: "{autodesktop}\Etimokart"; Filename: "{app}\Etimokart.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\Etimokart.exe"; Description: "{cm:LaunchProgram,Etimokart}"; Flags: nowait postinstall skipifsilent
