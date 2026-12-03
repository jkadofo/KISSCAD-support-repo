@echo off

set current_line=0
set lines_to_skip=0
set line_data=""
set lineWasProcessed=1

set numItems=0
set numItemsFound=0

set script_error_info=""

REM Prompt for the path to the library file
REM set library_file_path=kisscadlib.kcl
set /P library_file_path="Enter the library file name or path: "

if not exist "%library_file_path%" (
	set script_error_info=Could not find the file %library_file_path%
	goto failure_end
)
echo.

REM Resolve the full unquoted path of the file:
for /F "usebackq tokens=*" %%i in (`dir /b /s "%library_file_path%"`) do set library_file_path=%%i


:get_first_line
for /F "usebackq tokens=*" %%i in ("%library_file_path%") do set current_line=1 && set line_data=%%i && goto process_first_line

:process_first_line
REM The first line of the library is the total number of library items
set numItems=%line_data%
set lineWasProcessed=0
set lines_to_skip=%current_line%
set /A current_line=%current_line%+1

:get_next_line
REM Read the current line data and parse
for /F "usebackq skip=%lines_to_skip% tokens=*" %%i in ("%library_file_path%") do set line_data=%%i && set lineWasProcessed=1 && goto end_for

:end_for
REM If the `for` command did not execute then we are at EOF
if %lineWasProcessed% LEQ 0 goto success_end 
set lineWasProcessed=0

REM Process the read data
REM echo Current line - %current_line%: %line_data%

REM This is expected to be library part description line. We will go ahead and tokenize it into the various parts
for /F "delims=, tokens=1-6" %%a in ("%line_data%") do (
	set partHandle=%%a
	set partName=%%b
	set partGroupName=%%c
	set partSize_x=%%d
	set partSize_y=%%e
	set partElemCount=%%f
)


set /A numItemsFound=%numItemsFound%+1
echo %numItemsFound%: %partHandle% ---  %partName% ---  %partGroupName% ---  %partSize_x%x%partSize_y% --- sub-elements = %partElemCount%

set /A lines_to_skip=%current_line%+%partElemCount%
set /A current_line=%lines_to_skip%+1
REM echo Current line is: %current_line%
goto get_next_line


:success_end
echo.
echo.
echo ----------------------------------------------------------------
echo Script ended successfully
echo Expected number of items is: %numItems%
echo Found number of items is: %numItemsFound%
goto end_script


:failure_end
echo.
echo Error processing script: %script_error_info%


:end_script
echo.
pause
