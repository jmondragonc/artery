; Instalador de Windows. Lo compila `empaquetar-windows.ps1`, que define Version, Origen y Salida.
[Setup]
AppId={{6C0E0F0B-6B5B-4C58-9B0E-2B8B5F1D7A41}
AppName=Artery
AppVersion={#Version}
AppPublisher=Joseph Mondragón
AppPublisherURL=https://github.com/jmondragonc/artery
DefaultDirName={autopf}\Artery
DisableProgramGroupPage=yes
; Se instala solo para la cuenta actual: no pide permisos de administración.
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
LicenseFile={#Origen}\licenses\Artery.txt
SetupIconFile=artery.ico
UninstallDisplayIcon={app}\artery.exe
OutputDir={#Salida}
OutputBaseFilename=Artery-{#Version}-windows-x64-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "pt"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"
Name: "de"; MessagesFile: "compiler:Languages\German.isl"
Name: "ru"; MessagesFile: "compiler:Languages\Russian.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; Flags: unchecked

[Files]
Source: "{#Origen}\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{autoprograms}\Artery"; Filename: "{app}\artery.exe"
Name: "{autodesktop}\Artery"; Filename: "{app}\artery.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\artery.exe"; Description: "{cm:LaunchProgram,Artery}"; Flags: nowait postinstall skipifsilent
