if exist %1 (
    goto :Patch
) else (
    @echo "No patch file specified. Aborting."
    pause
    exit /b 1
)

:Patch
set "PYTHON_CMD="

REM Find possible python binary

REM Is it the universal py launcher?
py -3 -c "import sys" >nul 2>&1
if %errorlevel% equ 0 (
    set "PYTHON_CMD=py -3"
    goto :Python_Set
)

REM Is it the Python binary in the user's PATH?
python -c "import sys" >nul 2>&1
if %errorlevel% equ 0 (
    set "PYTHON_CMD=python"
    goto :Python_Set
)

REM Is it the Python binary but named `python3` for some reason?
python3 -c "import sys" >nul 2>&1
if %errorlevel% equ 0 (
    set "PYTHON_CMD=python3"
    goto :Python_Set
)

@echo ""
@echo "ERROR: Python could not be found on this system."
@echo "Please install Python on your system before running the patcher."
@echo "You can get it from the Microsoft Store".
pause
exit /b 1

:Python_Set
@echo "Extracting game data..."
"%~dp0\bin\wit.exe" extract -s "%~dp0\vanilla" -D tmp -o --psel DATA || pause
@echo "Patching data, please wait..."
python3 "%~dp0\patcher.py" "%1" || pause
@echo "Putting it all back together..."
"%~dp0\bin\wit.exe" copy tmp -o "%~n1.wbfs" || pause
rd /s /q tmp
@echo "Done! Your patched file is named %~n1.wbfs."
pause
