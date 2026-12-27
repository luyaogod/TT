@echo off
chcp 65001 >nul
rem Build the TT Desktop payload stage (x64): frontend + tt.exe + example
rem config + README + skills + tzs engine + designer.
rem
rem TT only ships the Desktop product. This script stages an internal payload;
rem it does not create a standalone CLI/portable distribution.
rem
rem NOTE: this file must stay ASCII-only. cmd.exe parses .bat bytes in the OEM
rem       codepage, so UTF-8 Chinese in a .bat breaks the parser.
rem
rem NOTE: never package this machine's config.json or erp_data.db. They hold
rem       real credentials/customer data. Desktop users configure the app in
rem       the desktop window; config.example.json is the only config shipped.
setlocal
cd /d "%~dp0"

rem Release version: read from the repo-root VERSION file, the ONE place a
rem version number is written. Injected into the binary via -ldflags.
set VERSION=
for /f "usebackq delims=" %%v in ("VERSION") do if not defined VERSION set VERSION=%%v
if not defined VERSION (echo MISSING VERSION file ^(repo root^) & exit /b 1)
powershell -NoProfile -Command "exit ([int]((Get-Content VERSION -Raw).Trim() -notmatch '^\d+\.\d+\.\d+$'))" || (echo BAD VERSION in VERSION file: %VERSION% -- expected MAJOR.MINOR.PATCH & exit /b 1)

set STAGE=.tmp-build\tt-desktop-payload

rem The stage is ours to rebuild. dist\ holds release artifacts, so never wipe
rem it as a whole.
if exist "%STAGE%" rmdir /s /q "%STAGE%"
mkdir "%STAGE%"

echo [1/5] Building Desktop renderer (web/dist) ...
pushd web
if not exist node_modules (
    call npm install
    if errorlevel 1 (
        echo NPM INSTALL FAILED
        popd
        exit /b 1
    )
)
call npm run build
if errorlevel 1 (
    echo FRONTEND BUILD FAILED
    popd
    exit /b 1
)
popd
rem main.go embeds web/dist, so the renderer must exist before go build.
if not exist "web\dist\index.html" (echo MISSING web\dist\index.html & exit /b 1)

echo [2/5] Building tt.exe (v%VERSION%, x64) ...
rem Built straight into the stage, never into the repo root. The exe must sit
rem next to skills/ because the embedded CLI reads <exe dir>\skills.
set "GOARCH=amd64"
set "CGO_ENABLED=0"
call go build -trimpath -ldflags "-X github.com/luyaogod/TT/internal/cli.Version=%VERSION%" -o "%STAGE%\tt.exe" .
if errorlevel 1 (
    set "GOARCH="
    set "CGO_ENABLED="
    echo BUILD FAILED
    exit /b 1
)
set "GOARCH="
set "CGO_ENABLED="

echo [3/5] Staging example config, README and skills ...
copy /y config.example.json "%STAGE%\" >nul || (echo COPY config.example.json FAILED & exit /b 1)
copy /y README.md "%STAGE%\" >nul || (echo COPY README.md FAILED & exit /b 1)
xcopy /e /i /y /q skills "%STAGE%\skills" >nul || (echo COPY skills FAILED & exit /b 1)
rem No config.json and no .portable marker: this payload is Desktop-only.
rem build_desktop.bat adds .desktop, which tt update uses to refuse self-replace.

echo [4/5] Staging the .tzs engine (C#) and designer payload ...
rem Exactly three files: engine\out\ also holds probe programs that must NOT ship.
rem tzs-cli.exe is not shipped; the Go client in internal/dev/tzs is the entry.
set TZSENGINE=engine\out
for %%f in (tzs-server.exe TzsCli.dll TzsCli.Designer.dll) do (
    if not exist "%TZSENGINE%\%%f" (
        echo MISSING %TZSENGINE%\%%f -- build the engine first, see engine\BUILD.md
        exit /b 1
    )
)
if not exist "%STAGE%\tzs" mkdir "%STAGE%\tzs"
for %%f in (tzs-server.exe TzsCli.dll TzsCli.Designer.dll) do (
    copy /y "%TZSENGINE%\%%f" "%STAGE%\tzs\" >nul || (echo COPY engine %%f FAILED & exit /b 1)
)

set TZSDESIGNER_DEFAULT=engine\designer
if "%TZSDESIGNER%"=="" set TZSDESIGNER=%TZSDESIGNER_DEFAULT%
if not exist "%TZSDESIGNER%\SpecDesignerCommon.dll" (
    echo NOT A DESIGNER DIRECTORY: %TZSDESIGNER%
    echo   expected SpecDesignerCommon.dll in it. See engine\BUILD.md.
    exit /b 1
)
if not exist "%STAGE%\tzs\designer" mkdir "%STAGE%\tzs\designer"
xcopy /y /q "%TZSDESIGNER%\*.dll" "%STAGE%\tzs\designer\" >nul || (echo COPY designer FAILED & exit /b 1)
echo     designer staged from %TZSDESIGNER%

echo [5/5] Verifying Desktop payload ...
if not exist "%STAGE%\tt.exe" (echo MISSING staged tt.exe & exit /b 1)
if not exist "%STAGE%\config.example.json" (echo MISSING config.example.json & exit /b 1)
if not exist "%STAGE%\skills\tt-erp-debug\SKILL.md" (echo MISSING skills payload & exit /b 1)
if not exist "%STAGE%\tzs\designer\SpecDesignerCommon.dll" (echo MISSING designer payload & exit /b 1)
if exist "%STAGE%\config.json" (echo payload MUST NOT carry config.json & exit /b 1)
if exist "%STAGE%\.portable" (echo payload MUST NOT carry .portable & exit /b 1)
endlocal
exit /b 0
