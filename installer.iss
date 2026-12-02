; ============================================================================
; Window Shield for OBS - Inno Setup 安装脚本
;
; 编译前请先构建插件（输出 RelWithDebInfo 配置）：
;   cmake --preset windows-x64
;   cmake --build --preset windows-x64
;
; 然后用 Inno Setup IDE 打开本文件按 F9，或命令行执行：
;   "C:\Program Files\Inno Setup 7\ISCC.exe" installer.iss
;
; 生成的安装包位于 dist\window-shield-for-obs-<版本>-setup.exe
; ============================================================================

#define MyAppName "Window Shield for OBS"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "jiejiebiezheyang"
#define MyAppURL "https://github.com/jiejiebiezheyang/window-shield-for-obs"
#define MyPluginDir "window-shield-for-obs"
#define MyBuildDir AddBackslash(SourcePath) + "build_x64\RelWithDebInfo"
#define MyDataDir AddBackslash(SourcePath) + "data"

[Setup]
; AppId 是安装包的唯一标识，升级/卸载靠它识别，发布后不要修改
AppId={{4EAA952F-D28B-41B1-B493-746850032F12}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}/releases
; OBS 33+ 的第三方插件目录；需要管理员权限写入 ProgramData
DefaultDirName={commonappdata}\obs-studio\plugins\{#MyPluginDir}
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#SourcePath}\dist
OutputBaseFilename=window-shield-for-obs-{#MyAppVersion}-setup
Compression=lzma
SolidCompression=yes
WizardStyle=modern
UninstallDisplayName={#MyAppName}
; 安装文件被占用时提示关闭 OBS（不自动重启）
CloseApplications=yes
RestartApplications=no
DirExistsWarning=no

[Languages]
Name: "chinesesimplified"; MessagesFile: "compiler:Languages\ChineseSimplified.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Files]
; 插件 DLL（OBS 33 新布局：<插件名>\<插件名>.dll）
Source: "{#MyBuildDir}\window-shield-for-obs.dll"; DestDir: "{app}"; Flags: ignoreversion
; 调试符号，便于分析崩溃报告
Source: "{#MyBuildDir}\window-shield-for-obs.pdb"; DestDir: "{app}"; Flags: ignoreversion
; 插件的 data 目录（locale 等）
Source: "{#MyDataDir}\*"; DestDir: "{app}\data"; Flags: ignoreversion recursesubdirs createallsubdirs

[InstallDelete]
; 覆盖安装前清掉旧 data，避免残留过时文件
Type: filesandordirs; Name: "{app}\data"

[UninstallDelete]
; 卸载时清掉 data 目录（其中的文件可能是插件运行时生成的）
Type: filesandordirs; Name: "{app}\data"

[Code]
var
  FoundOBS: Boolean;

procedure CheckOBSOutput(const S: String; const Error, FirstLine: Boolean);
begin
  if (not Error) and (Pos('obs64.exe', Lowercase(S)) > 0) then
    FoundOBS := True;
end;

function IsOBSRunning: Boolean;
var
  ResultCode: Integer;
begin
  FoundOBS := False;
  ExecAndLogOutput(ExpandConstant('{sys}\tasklist.exe'),
    '/FI "IMAGENAME eq obs64.exe" /NH', '', SW_HIDE,
    ewWaitUntilTerminated, ResultCode, @CheckOBSOutput);
  Result := FoundOBS;
end;

function InitializeSetup: Boolean;
begin
  Result := True;
  if IsOBSRunning then
  begin
    MsgBox('OBS Studio 正在运行。' + #13#10#13#10 +
           '请先完全退出 OBS 再安装，否则插件 DLL 会被占用，安装无法完成。',
           mbError, MB_OK);
    Result := False;
  end;
end;

function InitializeUninstall: Boolean;
begin
  Result := True;
  if IsOBSRunning then
  begin
    MsgBox('OBS Studio 正在运行，无法卸载插件。' + #13#10#13#10 +
           '请先完全退出 OBS 再卸载。', mbError, MB_OK);
    Result := False;
  end;
end;
