
@echo off
setlocal EnableExtensions

title Python Virtual Environment Setup

echo ============================================
echo       AUTOMATIC PYTHON ENVIRONMENT SETUP
echo ============================================
echo.

set "PYTHON_CMD="

REM --------------------------------------------
REM 1. Search for suitable Python versions
REM --------------------------------------------

echo Searching for installed Python versions...
echo.

REM Prefer Python 3.12
call :CHECK_PYTHON py -3.12

REM Try Python 3.11
if not defined PYTHON_CMD call :CHECK_PYTHON py -3.11

REM Try Python 3.13
if not defined PYTHON_CMD call :CHECK_PYTHON py -3.13

REM Try Python 3.10
if not defined PYTHON_CMD call :CHECK_PYTHON py -3.10

REM Try Python 3.9 (only if project compatibility allows)
REM Uncomment the following line if needed:
REM if not defined PYTHON_CMD call :CHECK_PYTHON py -3.9

REM Search for Python in PATH
if not defined PYTHON_CMD (
    echo Searching Python in system PATH...

    for /f "delims=" %%P in ('where python 2^>nul') do (
        if not defined PYTHON_CMD (
            call :CHECK_PYTHON "%%P"
        )
    )
)

REM --------------------------------------------
REM 2. Check if Python was found
REM --------------------------------------------

if not defined PYTHON_CMD (
    echo.
    echo ERROR: No suitable Python installation found!
    echo.
    echo Please install Python 3.10, 3.11, 3.12 or 3.13.
    echo https://www.python.org/downloads/
    goto ERROR
)

echo.
echo Selected Python:
echo %PYTHON_CMD%
call %PYTHON_CMD% --version

REM --------------------------------------------
REM 3. Check requirements.txt
REM --------------------------------------------

if not exist requirements.txt (
    echo.
    echo ERROR: requirements.txt was not found!
    echo Make sure this BAT file is in your project folder.
    goto ERROR
)

REM --------------------------------------------
REM 4. Create virtual environment
REM --------------------------------------------

echo.
echo ============================================
echo Creating virtual environment...
echo ============================================

if not exist venv\Scripts\python.exe (
    call %PYTHON_CMD% -m venv venv

    if errorlevel 1 (
        echo ERROR: Failed to create virtual environment.
        goto ERROR
    )
) else (
    echo Existing virtual environment detected.
)

set "VENV_PYTHON=venv\Scripts\python.exe"

REM --------------------------------------------
REM 5. Upgrade pip
REM --------------------------------------------

echo.
echo ============================================
echo Upgrading pip...
echo ============================================

call "%VENV_PYTHON%" -m pip install --upgrade pip

if errorlevel 1 (
    echo ERROR: Failed to upgrade pip.
    goto ERROR
)

REM --------------------------------------------
REM 6. Install requirements.txt
REM --------------------------------------------

echo.
echo ============================================
echo Installing project dependencies...
echo ============================================

call "%VENV_PYTHON%" -m pip install -r requirements.txt

if errorlevel 1 (
    echo ERROR: Failed to install requirements.
    goto ERROR
)

REM --------------------------------------------
REM 7. Install imageio-ffmpeg
REM --------------------------------------------

echo.
echo ============================================
echo Installing imageio-ffmpeg...
echo ============================================

call "%VENV_PYTHON%" -m pip install imageio-ffmpeg

if errorlevel 1 (
    echo ERROR: Failed to install imageio-ffmpeg.
    goto ERROR
)

REM --------------------------------------------
REM 8. Setup completed
REM --------------------------------------------

echo.
echo ============================================
echo       SETUP COMPLETED SUCCESSFULLY!
echo ============================================
echo.
echo Python version:
call "%VENV_PYTHON%" --version

echo.
echo Virtual environment:
echo %CD%\venv

echo.
echo To activate your environment, run:
echo     venv\Scripts\activate.bat

echo.
echo To run your Python project:
echo     venv\Scripts\python.exe main.py

echo.
pause
exit /b 0

REM ============================================
REM PYTHON VERSION CHECK FUNCTION
REM ============================================

:CHECK_PYTHON

if defined PYTHON_CMD exit /b 0

call %* -c "import sys; sys.exit(0 if (3,10) <= sys.version_info[:2] < (3,14) else 1)" >nul 2>&1

if not errorlevel 1 (
    set "PYTHON_CMD=%*"
    echo Found compatible Python: %*
)

exit /b 0

:ERROR
echo.
echo SETUP FAILED!
pause
exit /b 1
