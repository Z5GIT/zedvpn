; Zed VPN — the Windows installer (r31, Inno Setup 6).
;
; The owner's report: the CI produced a portable folder/zip, and the app
; died with missing-DLL errors unless the user installed the Visual C++
; Redistributable by hand. This script builds a REAL installer:
;   * Program Files install, Start Menu entry, optional desktop shortcut,
;     an uninstaller (Apps & features), the pubspec version, the app icon;
;   * admin elevation (the app itself is requireAdministrator: the Wintun
;     adapter and the WFP strict-route filters refuse a normal token);
;   * the MSVC runtime twice over: the CRT DLLs ship APP-LOCAL beside
;     zedvpn.exe (the CI stages them from the build's own VS redist and
;     proves every PE import resolves), AND the matching vc_redist.x64.exe
;     runs silently when the system runtime is missing;
;   * AppMutex = the app's single-instance mutex: setup and uninstall ask
;     to close a running Zed VPN first (the Restart Manager closes it);
;   * uninstall runs `zedvpn.exe --cleanup` first: restores an OS proxy a
;     crashed session left set, deletes the logon task and asks wintun.dll
;     to remove its driver.
;
; Compiled by .github/workflows/windows-installer.yml:
;   iscc /DAppVersion=1.0.5 /DAppBuild=6 /DSourceDir=<bundle>
;        /DRedistFile=<vc_redist.x64.exe> /DOutputDir=<dist> zedvpn.iss
; and, for the native Windows ARM64 build, by windows-installer-arm64.yml
; with /DAppArch=arm64 (/DRedistFile=<vc_redist.arm64.exe>). AppArch
; defaults to x64, which leaves the x64 installer exactly as before.

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef AppBuild
  #define AppBuild "0"
#endif
#ifndef SourceDir
  #define SourceDir "..\..\build\windows\x64\runner\Release"
#endif
#ifndef RedistFile
  #define RedistFile ""
#endif
#ifndef AppArch
  #define AppArch "x64"
#endif
#if AppArch == "arm64"
  #define ArchAllowed "arm64"
  #define RedistName "vc_redist.arm64.exe"
  #define RuntimesKey "arm64"
#else
  #define ArchAllowed "x64compatible"
  #define RedistName "vc_redist.x64.exe"
  #define RuntimesKey "x64"
#endif
#ifndef OutputDir
  #define OutputDir "..\..\dist"
#endif

[Setup]
AppId={{5E2B9C4A-7D31-4F8E-A6B2-1C9D3E7F0A54}
AppName=Zed VPN
AppVersion={#AppVersion}
AppVerName=Zed VPN {#AppVersion}
AppPublisher=Z5GIT
AppPublisherURL=https://github.com/Z5GIT/zvpn
AppSupportURL=https://t.me/z_index_net
VersionInfoVersion={#AppVersion}.{#AppBuild}
VersionInfoProductName=Zed VPN
VersionInfoCompany=Z5GIT
VersionInfoDescription=Zed VPN Setup
DefaultDirName={autopf}\Zed VPN
DefaultGroupName=Zed VPN
DisableProgramGroupPage=yes
PrivilegesRequired=admin
ArchitecturesAllowed={#ArchAllowed}
ArchitecturesInstallIn64BitMode={#ArchAllowed}
; Windows 10 1809+ (the runner's manifest targets Windows 10/11).
MinVersion=10.0.17763
OutputDir={#OutputDir}
OutputBaseFilename=zedvpn-{#AppVersion}-windows-{#AppArch}-setup
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\zedvpn.exe
UninstallDisplayName=Zed VPN
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
AppMutex=ZEDVPN_SingleInstance_Mutex
CloseApplications=yes
RestartApplications=no
SetupLogging=yes
; Round 32 — the setup UI speaks every app language. The OS UI language
; picks the default (LanguageDetectionMethod=uilanguage matches each .isl's
; LanguageID: fa $0429, en $0409, ru $0419, zh-Hans $0804, tk $0442) and
; the language dialog is always shown so the user can override it.
ShowLanguageDialog=yes
LanguageDetectionMethod=uilanguage

[Languages]
; English and Russian ship with every Inno Setup 6 install ("compiler:").
; Farsi and Chinese Simplified are Inno's user-contributed translations,
; vendored VERBATIM from jrsoftware/issrc tag is-6_7_1 (the runner's ISCC
; is 6.7.1) with their own headers; Turkmen has no Inno translation and is
; written for this project from Default.isl. Licence:
; licenses/inno-setup-isl-LICENSE.txt.
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "persian"; MessagesFile: "languages\Farsi.isl"
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"
Name: "chinesesimplified"; MessagesFile: "languages\ChineseSimplified.isl"
Name: "turkmen"; MessagesFile: "languages\Turkmen.isl"

[CustomMessages]
; The project's own installer strings, in all five app languages.
english.VCRedistStatus=Installing the Microsoft Visual C++ runtime...
persian.VCRedistStatus=در حال نصب Microsoft Visual C++ Runtime...
russian.VCRedistStatus=Установка среды выполнения Microsoft Visual C++...
chinesesimplified.VCRedistStatus=正在安装 Microsoft Visual C++ 运行库...
turkmen.VCRedistStatus=Microsoft Visual C++ runtime gurnalýar...
english.CleanupStatus=Restoring network settings and removing the Zed VPN network driver...
persian.CleanupStatus=در حال بازگردانی تنظیمات شبکه و حذف درایور شبکه Zed VPN...
russian.CleanupStatus=Восстановление сетевых настроек и удаление сетевого драйвера Zed VPN...
chinesesimplified.CleanupStatus=正在恢复网络设置并移除 Zed VPN 网络驱动程序...
turkmen.CleanupStatus=Tor sazlamalary dikeldilýär we Zed VPN tor drýweri aýrylýar...
english.DesktopShortcutGroup=Shortcuts:
persian.DesktopShortcutGroup=میان‌برها:
russian.DesktopShortcutGroup=Ярлыки:
chinesesimplified.DesktopShortcutGroup=快捷方式：
turkmen.DesktopShortcutGroup=Gysga ýollar:
english.DesktopShortcut=Create a &desktop shortcut for Zed VPN
persian.DesktopShortcut=ایجاد میان‌بر Zed VPN روی &دسکتاپ
russian.DesktopShortcut=Создать &ярлык Zed VPN на рабочем столе
chinesesimplified.DesktopShortcut=创建 Zed VPN 桌面快捷方式(&D)
turkmen.DesktopShortcut=Zed VPN üçin &iş stolunda gysga ýol döret
english.LaunchZedVpn=Launch Zed VPN now
persian.LaunchZedVpn=اجرای Zed VPN
russian.LaunchZedVpn=Запустить Zed VPN
chinesesimplified.LaunchZedVpn=立即启动 Zed VPN
turkmen.LaunchZedVpn=Zed VPN-ni häzir işlet
english.UninstallZedVpn=Uninstall Zed VPN
persian.UninstallZedVpn=حذف Zed VPN
russian.UninstallZedVpn=Удалить Zed VPN
chinesesimplified.UninstallZedVpn=卸载 Zed VPN
turkmen.UninstallZedVpn=Zed VPN-ni aýyr

[Tasks]
Name: "desktopicon"; Description: "{cm:DesktopShortcut}"; GroupDescription: "{cm:DesktopShortcutGroup}"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
#if RedistFile != ""
Source: "{#RedistFile}"; DestDir: "{tmp}"; DestName: "{#RedistName}"; Flags: deleteafterinstall; Check: VCRedistNeeded
#endif

[Icons]
Name: "{group}\Zed VPN"; Filename: "{app}\zedvpn.exe"; WorkingDir: "{app}"
Name: "{group}\{cm:UninstallZedVpn}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\Zed VPN"; Filename: "{app}\zedvpn.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
#if RedistFile != ""
Filename: "{tmp}\{#RedistName}"; Parameters: "/install /quiet /norestart"; StatusMsg: "{cm:VCRedistStatus}"; Flags: waituntilterminated; Check: VCRedistNeeded
#endif
; Round 32 — the owner's real install ended with "Unable to execute file
; ... CreateProcess failed; code 740. The requested operation requires
; elevation". A postinstall entry runs as the ORIGINAL (non-elevated) user
; by default, and a plain CreateProcess can never start a
; requireAdministrator exe from a non-elevated token (ERROR_ELEVATION_
; REQUIRED = 740). `shellexec` launches it through ShellExecuteEx, which
; honours the manifest and shows the UAC consent, still as the original
; user (not the installing admin account, so HKCU and the tray land in the
; right profile).
Filename: "{app}\zedvpn.exe"; Description: "{cm:LaunchZedVpn}"; WorkingDir: "{app}"; Flags: shellexec nowait postinstall skipifsilent

[UninstallRun]
; The uninstaller is elevated (PrivilegesRequired=admin), so CreateProcess
; would already work here; `shellexec` keeps it correct even if that ever
; changes (ShellExecuteEx elevates a requireAdministrator target instead of
; failing with 740). runhidden + waituntilterminated work with shellexec.
Filename: "{app}\zedvpn.exe"; Parameters: "--cleanup"; WorkingDir: "{app}"; Flags: shellexec runhidden waituntilterminated; RunOnceId: "ZedVpnCleanup"

[Code]
// The system-wide VC++ 2015-2022 x64 runtime is registered here by every
// vc_redist.x64 since 2015. The app-local CRT already covers zedvpn.exe;
// this keeps anything that resolves the runtime system-wide covered too.
function VCRedistNeeded: Boolean;
var
  Installed: Cardinal;
begin
  Result := True;
  if RegQueryDWordValue(HKLM64, 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\{#RuntimesKey}', 'Installed', Installed) then
    Result := Installed <> 1;
end;

// Round 32 — the uninstall progress label names the cleanup step in the
// user's setup language while `zedvpn.exe --cleanup` runs ([UninstallRun]
// has no StatusMsg). No Exec/CreateProcess of zedvpn.exe lives in [Code].
procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
    UninstallProgressForm.StatusLabel.Caption := CustomMessage('CleanupStatus');
end;
