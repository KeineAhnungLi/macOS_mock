#define AppName "TEM8 Practice"
#define AppVersion "2026.03.23"
#define AppPublisher "HW"
#define AppExeName "TEM8Practice.exe"

[Setup]
AppId={{0A0C30F0-39A1-4B40-9A4B-335F9F4D77E5}}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={localappdata}\TEM8Practice
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputDir=setup
OutputBaseFilename=TEM8Practice-Setup
Compression=lzma
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayIcon={app}\{#AppExeName}

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional tasks:"

[Files]
Source: "dist\{#AppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "dist\data\questions.json"; DestDir: "{app}\data"; Flags: ignoreversion
Source: "dist\data\answer_key.json"; DestDir: "{app}\data"; Flags: ignoreversion
Source: "dist\data\answer_key.template.json"; DestDir: "{app}\data"; Flags: ignoreversion
Source: "dist\data\ai_review.template.json"; DestDir: "{app}\data"; Flags: ignoreversion
Source: "dist\data\user_progress.json"; DestDir: "{app}\data"; Flags: ignoreversion onlyifdoesntexist

[Dirs]
Name: "{app}\logs"

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExeName}"; Description: "Launch {#AppName}"; Flags: nowait postinstall skipifsilent

[Code]
var
  UpgradeBackupDir: string;

function BuildPath(const BasePath, ChildPath: string): string;
begin
  Result := AddBackslash(BasePath) + ChildPath;
end;

procedure BackupMutableFile(const SourcePath, RelativeTargetPath: string);
var
  TargetPath: string;
begin
  if not FileExists(SourcePath) then
    exit;

  TargetPath := BuildPath(UpgradeBackupDir, RelativeTargetPath);
  ForceDirectories(ExtractFileDir(TargetPath));
  if not CopyFile(SourcePath, TargetPath, False) then
    RaiseException('Failed to back up file: ' + SourcePath);
end;

procedure RestoreMutableFile(const RelativeSourcePath, TargetPath: string);
var
  SourcePath: string;
begin
  SourcePath := BuildPath(UpgradeBackupDir, RelativeSourcePath);
  if not FileExists(SourcePath) then
    exit;

  ForceDirectories(ExtractFileDir(TargetPath));
  if not CopyFile(SourcePath, TargetPath, False) then
    RaiseException('Failed to restore file: ' + TargetPath);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ExistingDir: string;
  ExistingExe: string;
begin
  Result := '';
  UpgradeBackupDir := '';
  ExistingDir := WizardDirValue();
  ExistingExe := BuildPath(ExistingDir, '{#AppExeName}');

  if not DirExists(ExistingDir) and not FileExists(ExistingExe) then
    exit;

  UpgradeBackupDir := ExpandConstant('{tmp}\TEM8PracticeUpgradeBackup');
  DelTree(UpgradeBackupDir, True, True, True);
  ForceDirectories(UpgradeBackupDir);

  try
    BackupMutableFile(BuildPath(ExistingDir, 'data\user_progress.json'), 'data\user_progress.json');
    BackupMutableFile(BuildPath(ExistingDir, 'data\ai_review.json'), 'data\ai_review.json');
  except
    Result := GetExceptionMessage();
    exit;
  end;

  if not DelTree(ExistingDir, True, True, True) then
    Result := 'Unable to remove the existing TEM8 Practice installation. Please close TEM8 Practice and try again.';
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if (CurStep <> ssPostInstall) or (UpgradeBackupDir = '') then
    exit;

  try
    RestoreMutableFile('data\user_progress.json', ExpandConstant('{app}\data\user_progress.json'));
    RestoreMutableFile('data\ai_review.json', ExpandConstant('{app}\data\ai_review.json'));
    DelTree(UpgradeBackupDir, True, True, True);
  except
    MsgBox(GetExceptionMessage(), mbError, MB_OK);
  end;
end;
