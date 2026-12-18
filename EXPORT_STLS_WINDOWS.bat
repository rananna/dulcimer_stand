@echo off
setlocal EnableExtensions DisableDelayedExpansion
REM ============================================================================
REM Appalachian Mountain Dulcimer Stand (v12.0) - Hardened Plate Exporter (v4)
REM Compatible with Windows 10/11 & OpenSCAD 2021.01 through Nightly
REM - Auto-detects newest .scad in Downloads + local folder (deduped)
REM - Safe with spaces, '&', '()', and '!' in filenames/folders & UNC shares
REM - Auto-enables --backend=Manifold on OpenSCAD 2024+ (10x-30x faster)
REM - CLI switches: --test-only | --3mf | --dry-run | --no-pause | --no-open
REM - Isolates per-plate logs in _logs\, validates non-empty STLs (>84 bytes)
REM - Writes manifest.txt + summary even on errors and opens STL folder
REM NOTE (SmartScreen): Right-click -> Properties -> Unblock on first run.
REM ============================================================================

pushd "%~dp0" >nul 2>&1
if errorlevel 1 (
  echo [ERROR] Could not access script directory "%~dp0".
  pause
  exit /b 1
)
set "SCRIPT_DIR=%CD%"

set "DRY_RUN=%DRY_RUN%"
if not defined DRY_RUN set "DRY_RUN=0"
set "EXT=%EXT%"
if not defined EXT set "EXT=stl"
set "TEST_ONLY=%TEST_ONLY%"
if not defined TEST_ONLY set "TEST_ONLY=0"
set "NO_PAUSE=%NO_PAUSE%"
if not defined NO_PAUSE set "NO_PAUSE=0"
set "NO_OPEN=%NO_OPEN%"
if not defined NO_OPEN set "NO_OPEN=0"
set "SCAD_FILE="

REM Parse optional CLI switches and/or dragged .scad file path
:parse_args
if "%~1"=="" goto :args_done
if /i "%~1"=="--dry-run" (
  set "DRY_RUN=1"
  shift
  goto :parse_args
)
if /i "%~1"=="--3mf" (
  set "EXT=3mf"
  shift
  goto :parse_args
)
if /i "%~1"=="--stl" (
  set "EXT=stl"
  shift
  goto :parse_args
)
if /i "%~1"=="--test-only" (
  set "TEST_ONLY=1"
  shift
  goto :parse_args
)
if /i "%~1"=="--no-pause" (
  set "NO_PAUSE=1"
  shift
  goto :parse_args
)
if /i "%~1"=="--no-open" (
  set "NO_OPEN=1"
  shift
  goto :parse_args
)
if not defined SCAD_FILE set "SCAD_FILE=%~1"
shift
goto :parse_args
:args_done

REM Normalize and validate EXT (strip leading dot, enforce stl or 3mf)
if "%EXT:~0,1%"=="." set "EXT=%EXT:~1%"
if /i "%EXT%"=="stl" (
  set "EXT=stl"
) else if /i "%EXT%"=="3mf" (
  set "EXT=3mf"
) else (
  echo [ERROR] Unsupported export format "%EXT%". Use EXT=stl or EXT=3mf.
  set "EXIT_RC=1"
  goto :finish_early
)

if defined SCAD_FILE goto :validate_scad

:scan_menu
set "COUNT=0"
for /L %%I in (1,1,12) do set "FILE_%%I="
set "DL_DIR=%USERPROFILE%\Downloads"
set "SAME_DIR=0"
if /i "%SCRIPT_DIR%"=="%DL_DIR%" set "SAME_DIR=1"

echo ============================================================================
echo   APPALACHIAN MOUNTAIN DULCIMER STAND v12.0 -- SELECT .SCAD TO EXPORT
echo ============================================================================
echo.

REM 1. Scan Downloads: dulcimer .scad files first, then fallback to any .scad
if not exist "%DL_DIR%" goto :scan_local
if "%SAME_DIR%"=="1" goto :scan_local
for /f "delims=" %%F in ('dir /b /a-d /o-d "%DL_DIR%\*dulcimer*.scad" 2^>nul') do (
  call :add_menu_item "Downloads" "%DL_DIR%\%%F" "%%F" 6
)
if "%COUNT%"=="0" (
  for /f "delims=" %%F in ('dir /b /a-d /o-d "%DL_DIR%\*.scad" 2^>nul') do (
    call :add_menu_item "Downloads" "%DL_DIR%\%%F" "%%F" 6
  )
)

:scan_local
REM 2. Scan script folder
for /f "delims=" %%F in ('dir /b /a-d /o-d "%SCRIPT_DIR%\*.scad" 2^>nul') do (
  call :add_menu_item "Local    " "%SCRIPT_DIR%\%%F" "%%F" 12
)

if "%COUNT%"=="0" (
  echo [ERROR] No .scad files found in Downloads or in "%SCRIPT_DIR%".
  echo         Download a .scad file from index.html ^(or GitHub Pages^) first,
  echo         or drag any .scad file directly onto this .bat file.
  set "EXIT_RC=1"
  goto :finish_early
)

echo   [R] Rescan Downloads and local folder
echo.
set "CHOICE="
set /p "CHOICE=Press ENTER for [1] (newest), type 1-%COUNT%, or R to rescan: "
setlocal EnableDelayedExpansion
set "CHOICE=!CHOICE:"=!"
set "CHOICE=!CHOICE: =!"
if /i "!CHOICE!"=="R" (
  endlocal
  echo.
  goto :scan_menu
)
if "!CHOICE!"=="" set "CHOICE=1"

REM Strict positive integer check (blocks letters, symbols, and octal 01/08/09!)
echo:!CHOICE!| findstr /r /c:"^[1-9][0-9]*$" >nul 2>&1
if errorlevel 1 (
  echo [ERROR] Invalid selection "!CHOICE!". Enter a number from 1 to %COUNT% without leading zeros.
  endlocal
  set "EXIT_RC=1"
  goto :finish_early
)
if !CHOICE! LSS 1 (
  echo [ERROR] Selection must be between 1 and %COUNT%.
  endlocal
  set "EXIT_RC=1"
  goto :finish_early
)
if !CHOICE! GTR %COUNT% (
  echo [ERROR] Selection must be between 1 and %COUNT%.
  endlocal
  set "EXIT_RC=1"
  goto :finish_early
)
for %%C in (!CHOICE!) do (
  endlocal
  set "PICK_IDX=%%C"
)
call set "SCAD_FILE=%%FILE_%PICK_IDX%%%"

:validate_scad
if not defined SCAD_FILE (
  echo [ERROR] No .scad file selected.
  set "EXIT_RC=1"
  goto :finish_early
)
if exist "%SCAD_FILE%\" (
  echo [ERROR] "%SCAD_FILE%" is a folder, not a .scad file.
  set "EXIT_RC=1"
  goto :finish_early
)
if not exist "%SCAD_FILE%" (
  echo [ERROR] SCAD file not found: "%SCAD_FILE%"
  set "EXIT_RC=1"
  goto :finish_early
)
for %%F in ("%SCAD_FILE%") do (
  set "SCAD_NAME=%%~nF"
  set "SCAD_DIR=%%~dpF"
  set "SCAD_EXT=%%~xF"
)
if /i not "%SCAD_EXT%"==".scad" (
  echo [ERROR] Expected a .scad file, got "%SCAD_EXT%" ^("%SCAD_FILE%"^).
  set "EXIT_RC=1"
  goto :finish_early
)

set "OUT_DIR=%SCRIPT_DIR%\STL_Export_%SCAD_NAME%"
set "LOG_DIR=%OUT_DIR%\_logs"

if exist "%SCAD_DIR%%SCAD_NAME%.json" (
  echo [WARN] Found OpenSCAD preset "%SCAD_NAME%.json". CLI export does not load .json presets automatically; edit values inside the .scad or download from index.html.
)

REM Locate OpenSCAD CLI: 1) PATH bare names via where, 2) explicit install paths, 3) Windows Registry
set "OPENSCAD_BIN="
for %%B in (openscad.com openscad.exe) do (
  if not defined OPENSCAD_BIN (
    for /f "delims=" %%W in ('where %%B 2^>nul') do (
      if not defined OPENSCAD_BIN set "OPENSCAD_BIN=%%W"
    )
  )
)
for %%P in (
  "%ProgramFiles%\OpenSCAD\openscad.com"
  "%ProgramFiles%\OpenSCAD\openscad.exe"
  "%ProgramFiles%\OpenSCAD (Nightly)\openscad.com"
  "%ProgramFiles%\OpenSCAD (Nightly)\openscad.exe"
  "%ProgramFiles(x86)%\OpenSCAD\openscad.com"
  "%ProgramFiles(x86)%\OpenSCAD\openscad.exe"
  "%LOCALAPPDATA%\Programs\OpenSCAD\openscad.com"
  "%LOCALAPPDATA%\Programs\OpenSCAD\openscad.exe"
  "%USERPROFILE%\scoop\apps\openscad\current\openscad.com"
  "%USERPROFILE%\scoop\apps\openscad\current\openscad.exe"
) do (
  if not defined OPENSCAD_BIN (
    if exist "%%~P" set "OPENSCAD_BIN=%%~P"
  )
)
if not defined OPENSCAD_BIN (
  for /f "tokens=2,*" %%A in ('reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\openscad.exe" /ve 2^>nul') do (
    if exist "%%~B" set "OPENSCAD_BIN=%%~B"
  )
)

if not defined OPENSCAD_BIN (
  echo [ERROR] OpenSCAD was not found on this PC.
  echo         Install OpenSCAD 2021.01+ from https://openscad.org/downloads.html
  echo         or add its folder to your Windows PATH, then re-run this script.
  set "EXIT_RC=1"
  goto :finish_early
)

REM Capture OpenSCAD version & auto-probe --backend=Manifold (2024+ Nightly speedup, 2021.01 safe)
set "OPENSCAD_VER="
for /f "delims=" %%V in ('"%OPENSCAD_BIN%" --version 2^>^&1') do (
  if not defined OPENSCAD_VER set "OPENSCAD_VER=%%V"
)
if not defined OPENSCAD_VER set "OPENSCAD_VER=Unknown"
set "BACKEND_FLAG="
"%OPENSCAD_BIN%" --help 2>&1 | findstr /i /c:"Manifold" >nul 2>&1
if not errorlevel 1 set "BACKEND_FLAG=--backend=Manifold"

if not exist "%OUT_DIR%" (
  mkdir "%OUT_DIR%"
  if errorlevel 1 (
    echo [ERROR] Could not create output folder "%OUT_DIR%" ^(check folder permissions^).
    set "EXIT_RC=1"
    goto :finish_early
  )
)
if not exist "%LOG_DIR%" (
  mkdir "%LOG_DIR%"
  if errorlevel 1 (
    echo [ERROR] Could not create log folder "%LOG_DIR%".
    set "EXIT_RC=1"
    goto :finish_early
  )
)

set "START_TIME=%TIME%"
set "MANIFEST=%OUT_DIR%\manifest.txt"
> "%MANIFEST%" echo Dulcimer Stand v12.0 Export Manifest (Exporter v4)
>> "%MANIFEST%" echo Source: "%SCAD_FILE%"
>> "%MANIFEST%" echo OpenSCAD: "%OPENSCAD_BIN%" ["%OPENSCAD_VER%"]
if defined BACKEND_FLAG (
  >> "%MANIFEST%" echo Backend: Manifold ^(auto-detected^)
) else (
  >> "%MANIFEST%" echo Backend: Default CGAL
)
>> "%MANIFEST%" echo Format: .%EXT% ^| Started: %DATE% %START_TIME%
>> "%MANIFEST%" echo.

set "CORE_OK=0"
set "CORE_FAIL=0"
set "OPT_OK=0"
set "OPT_SKIPPED=0"
set "OPT_WARN=0"
set "STEP_NUM=0"
if "%TEST_ONLY%"=="1" (
  set "TOTAL_PLATES=2"
) else (
  set "TOTAL_PLATES=13"
)

echo.
echo [INFO] OpenSCAD : "%OPENSCAD_BIN%" ["%OPENSCAD_VER%"]
if defined BACKEND_FLAG (
  echo [INFO] Backend  : Manifold ^(fast mode auto-detected^)
) else (
  echo [INFO] Backend  : Default CGAL
)
echo [INFO] Source   : "%SCAD_FILE%"
echo [INFO] Output   : "%OUT_DIR%"
echo [INFO] Logs     : "%LOG_DIR%"
echo [INFO] Format   : .%EXT%  ^(render_quality="export", $fn=72, bez_steps=18^)
if "%TEST_ONLY%"=="1" echo [INFO] Scope    : TEST COUPONS ONLY ^(--test-only^)
if "%DRY_RUN%"=="1" echo [INFO] Mode     : DRY RUN ^(commands logged only^)
echo.

REM Pre-check disabled flags in .scad (whitespace-safe, fail-safe on apron_text)
set "SKIP_WAIST=0"
set "SKIP_ACCENTS=0"
set "SKIP_BASE_INLAY=0"
set "SKIP_SIDE_INLAY=0"
set "F_BASE_MARQ=1"
set "F_BASE_PURF=1"
set "F_APRON_TXT=1"
set "F_SIDE_PURF=1"
set "F_SIDE_MOTIF_INLAY=1"

findstr /r /c:"^[ 	]*enable_waist_cradle[ 	]*=[ 	]*false[ 	]*;" "%SCAD_FILE%" >nul 2>&1 && set "SKIP_WAIST=1"
findstr /r /c:"^[ 	]*enable_column_accents[ 	]*=[ 	]*false[ 	]*;" "%SCAD_FILE%" >nul 2>&1 && set "SKIP_ACCENTS=1"
findstr /r /c:"^[ 	]*enable_base_marquetry[ 	]*=[ 	]*false[ 	]*;" "%SCAD_FILE%" >nul 2>&1 && set "F_BASE_MARQ=0"
findstr /r /c:"^[ 	]*enable_base_purfling[ 	]*=[ 	]*false[ 	]*;" "%SCAD_FILE%" >nul 2>&1 && set "F_BASE_PURF=0"
findstr /r /c:"^[ 	]*apron_text[ 	]*=[ 	]*\"\"[ 	]*;" "%SCAD_FILE%" >nul 2>&1 && set "F_APRON_TXT=0"
if "%F_BASE_MARQ%"=="0" if "%F_BASE_PURF%"=="0" if "%F_APRON_TXT%"=="0" set "SKIP_BASE_INLAY=1"
findstr /r /c:"^[ 	]*enable_purfling[ 	]*=[ 	]*false[ 	]*;" "%SCAD_FILE%" >nul 2>&1 && set "F_SIDE_PURF=0"
findstr /r /c:"^[ 	]*motif_style[ 	]*=[ 	]*\"blank_hole\"" "%SCAD_FILE%" >nul 2>&1 && set "F_SIDE_MOTIF_INLAY=0"
findstr /r /c:"^[ 	]*side_motif[ 	]*=[ 	]*\"minimalist\"" "%SCAD_FILE%" >nul 2>&1 && set "F_SIDE_MOTIF_INLAY=0"
if "%F_SIDE_PURF%"=="0" if "%F_SIDE_MOTIF_INLAY%"=="0" set "SKIP_SIDE_INLAY=1"

REM Render Core Plates & Tools
if "%TEST_ONLY%"=="1" (
  for %%M in (rail_and_latch_test rail_only_test) do (
    call :render_plate "CORE" "%%M"
    if errorlevel 1 goto :summary_and_exit
  )
  goto :summary_and_exit
)

for %%M in (
  rail_and_latch_test
  rail_only_test
  cork_cut_template
  plate_base_only
  plate_spine_and_hardware
  plate_side_left
  plate_side_right
) do (
  call :render_plate "CORE" "%%M"
  if errorlevel 1 goto :summary_and_exit
)

REM Render Optional Inlays & Waist Column
for %%M in (
  plate_base_inlays
  plate_spine_inlays
  plate_waist_column
  plate_yoke_inlays
  plate_inlay_left
  plate_inlay_right
) do (
  call :render_plate "OPT" "%%M"
)

:summary_and_exit
set "END_TIME=%TIME%"
echo.
echo ============================================================================
echo   SUMMARY: CORE_OK=%CORE_OK% CORE_FAIL=%CORE_FAIL% ^| OPT_OK=%OPT_OK% OPT_SKIPPED=%OPT_SKIPPED% OPT_WARN=%OPT_WARN%
echo   Started: %START_TIME%  Finished: %END_TIME%
echo   Manifest: "%MANIFEST%"
echo ============================================================================
>> "%MANIFEST%" echo.
>> "%MANIFEST%" echo SUMMARY: CORE_OK=%CORE_OK% CORE_FAIL=%CORE_FAIL% OPT_OK=%OPT_OK% OPT_SKIPPED=%OPT_SKIPPED% OPT_WARN=%OPT_WARN%
>> "%MANIFEST%" echo Finished: %DATE% %END_TIME%

set "EXIT_RC=0"
if %CORE_FAIL% GTR 0 set "EXIT_RC=1"
if %OPT_WARN% GTR 0 set "EXIT_RC=1"

if "%DRY_RUN%"=="0" if "%NO_OPEN%"=="0" if %CORE_FAIL% EQU 0 (
  start "" explorer "%OUT_DIR%"
)

:finish_early
if "%NO_PAUSE%"=="0" pause
popd >nul 2>&1
exit /b %EXIT_RC%

REM ============================================================================
REM SUBROUTINES
REM ============================================================================
:add_menu_item
REM %1=label, %2=full_path, %3=filename, %4=max_count
setlocal DisableDelayedExpansion
set /a NEXT_CNT=COUNT + 1
if %NEXT_CNT% GTR %~4 (
  endlocal
  exit /b 0
)
set "DISP_LBL=%~1"
set "DISP_PATH=%~2"
set "DISP_NAME=%~3"
for %%I in ("%~2") do (
  set "DISP_TIME=%%~tI"
  set "DISP_SIZE=%%~zI"
)
setlocal EnableDelayedExpansion
echo   [!NEXT_CNT!] [!DISP_LBL!] !DISP_NAME!  ^(!DISP_TIME!, !DISP_SIZE! bytes^)
endlocal
for /f "tokens=1,* delims=|" %%A in ("%NEXT_CNT%|%DISP_PATH%") do (
  endlocal
  set "COUNT=%%A"
  set "FILE_%%A=%%B"
)
exit /b 0

:render_plate
REM %1=CORE|OPT, %2=view_mode
set "P_KIND=%~1"
set "P_MODE=%~2"
set /a STEP_NUM+=1
set "LOG_FILE=%LOG_DIR%\openscad_%P_MODE%.log"
set "OUT_FILE=%OUT_DIR%\%P_MODE%.%EXT%"

set "PRE_SKIP=0"
if "%P_KIND%"=="OPT" (
  if "%P_MODE%"=="plate_waist_column" if "%SKIP_WAIST%"=="1" set "PRE_SKIP=1"
  if "%P_MODE%"=="plate_yoke_inlays"  if "%SKIP_WAIST%"=="1" set "PRE_SKIP=1"
  if "%P_MODE%"=="plate_spine_inlays" if "%SKIP_ACCENTS%"=="1" set "PRE_SKIP=1"
  if "%P_MODE%"=="plate_yoke_inlays"  if "%SKIP_ACCENTS%"=="1" set "PRE_SKIP=1"
  if "%P_MODE%"=="plate_base_inlays"  if "%SKIP_BASE_INLAY%"=="1" set "PRE_SKIP=1"
  if "%P_MODE%"=="plate_inlay_left"   if "%SKIP_SIDE_INLAY%"=="1" set "PRE_SKIP=1"
  if "%P_MODE%"=="plate_inlay_right"  if "%SKIP_SIDE_INLAY%"=="1" set "PRE_SKIP=1"
)

if "%PRE_SKIP%"=="1" (
  set /a OPT_SKIPPED+=1
  if exist "%OUT_FILE%" del /q "%OUT_FILE%" >nul 2>&1
  if exist "%LOG_FILE%" del /q "%LOG_FILE%" >nul 2>&1
  echo [%STEP_NUM%/%TOTAL_PLATES%] [SKIP] %P_MODE%.%EXT% ^(disabled in .scad^)
  >> "%MANIFEST%" echo [OPT SKIP] %P_MODE%.%EXT% reason=flag_disabled
  exit /b 0
)

if "%DRY_RUN%"=="1" (
  echo [%STEP_NUM%/%TOTAL_PLATES%] [DRY]  "%OPENSCAD_BIN%" %BACKEND_FLAG% -o "%OUT_FILE%" -D "view_mode=\"%P_MODE%\"" -D "render_quality=\"export\"" "%SCAD_FILE%"
  >> "%MANIFEST%" echo [DRY] "%OPENSCAD_BIN%" %BACKEND_FLAG% -o "%OUT_FILE%" -D "view_mode=\"%P_MODE%\"" -D "render_quality=\"export\"" "%SCAD_FILE%"
  if "%P_KIND%"=="CORE" (
    set /a CORE_OK+=1
  ) else (
    set /a OPT_OK+=1
  )
  exit /b 0
)

echo [%STEP_NUM%/%TOTAL_PLATES%] [%P_KIND%] Rendering %P_MODE%.%EXT% ...
if exist "%OUT_FILE%" del /q "%OUT_FILE%" >nul 2>&1
"%OPENSCAD_BIN%" %BACKEND_FLAG% -o "%OUT_FILE%" -D "view_mode=\"%P_MODE%\"" -D "render_quality=\"export\"" "%SCAD_FILE%" > "%LOG_FILE%" 2>&1
set "RC=%errorlevel%"

set "SZ=0"
if exist "%OUT_FILE%" for %%Z in ("%OUT_FILE%") do set "SZ=%%~zZ"
set "MIN_BYTES=0"
if /i "%EXT%"=="stl" set "MIN_BYTES=84"

setlocal EnableDelayedExpansion
set "IS_EMPTY=0"
if !SZ! LEQ !MIN_BYTES! set "IS_EMPTY=1"
if !RC! NEQ 0 (
  if exist "!OUT_FILE!" del /q "!OUT_FILE!" >nul 2>&1
  if "!P_KIND!"=="CORE" (
    echo   [ERROR] Core plate !P_MODE!.!EXT! failed ^(exit !RC!^). Log: "!LOG_FILE!"
    findstr /i /c:"ERROR:" /c:"WARNING:" "!LOG_FILE!" 2>nul
    >> "!MANIFEST!" echo [CORE FAIL] !P_MODE!.!EXT! exit=!RC! log=_logs\openscad_!P_MODE!.log
    endlocal
    set /a CORE_FAIL+=1
    exit /b 1
  ) else (
    findstr /i /c:"Assertion" /c:"assert(" /c:"top level object is empty" "!LOG_FILE!" >nul 2>&1
    if !errorlevel! EQU 0 (
      echo   [NOTE] !P_MODE!.!EXT! skipped by OpenSCAD guard.
      >> "!MANIFEST!" echo [OPT SKIP] !P_MODE!.!EXT! reason=assert_guard
      endlocal
      set /a OPT_SKIPPED+=1
      exit /b 0
    ) else (
      echo   [WARN] Optional plate !P_MODE!.!EXT! failed ^(exit !RC!^). Log: "!LOG_FILE!"
      findstr /i /c:"ERROR:" /c:"WARNING:" "!LOG_FILE!" 2>nul
      >> "!MANIFEST!" echo [OPT WARN] !P_MODE!.!EXT! exit=!RC! log=_logs\openscad_!P_MODE!.log
      endlocal
      set /a OPT_WARN+=1
      exit /b 0
    )
  )
)

if !IS_EMPTY! EQU 1 (
  if exist "!OUT_FILE!" del /q "!OUT_FILE!" >nul 2>&1
  if "!P_KIND!"=="CORE" (
    echo   [ERROR] Core plate !P_MODE!.!EXT! produced empty geometry ^(!SZ! bytes^). Log: "!LOG_FILE!"
    findstr /i /c:"ERROR:" /c:"WARNING:" "!LOG_FILE!" 2>nul
    >> "!MANIFEST!" echo [CORE FAIL] !P_MODE!.!EXT! size=!SZ! log=_logs\openscad_!P_MODE!.log
    endlocal
    set /a CORE_FAIL+=1
    exit /b 1
  ) else (
    findstr /i /c:"Assertion" /c:"assert(" /c:"top level object is empty" "!LOG_FILE!" >nul 2>&1
    if !errorlevel! EQU 0 (
      echo   [NOTE] !P_MODE!.!EXT! produced empty object ^(skipped^).
      >> "!MANIFEST!" echo [OPT SKIP] !P_MODE!.!EXT! reason=empty_object
      endlocal
      set /a OPT_SKIPPED+=1
      exit /b 0
    ) else (
      echo   [WARN] Optional plate !P_MODE!.!EXT! produced empty file ^(!SZ! bytes^). Log: "!LOG_FILE!"
      findstr /i /c:"ERROR:" /c:"WARNING:" "!LOG_FILE!" 2>nul
      >> "!MANIFEST!" echo [OPT WARN] !P_MODE!.!EXT! size=!SZ! log=_logs\openscad_!P_MODE!.log
      endlocal
      set /a OPT_WARN+=1
      exit /b 0
    )
  )
)

echo   [OK]   !P_MODE!.!EXT! ^(!SZ! bytes^)
>> "!MANIFEST!" echo [!P_KIND! OK] !P_MODE!.!EXT! size=!SZ!
endlocal
if "%P_KIND%"=="CORE" (
  set /a CORE_OK+=1
) else (
  set /a OPT_OK+=1
)
exit /b 0
