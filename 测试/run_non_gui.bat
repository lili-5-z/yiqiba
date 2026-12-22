@echo off
setlocal
cd /d "%~dp0"
if "%JMETER_BIN%"=="" set "JMETER_BIN=C://Users//chash//Desktop//apache-jmeter-5.6.2//bin//jmeter.bat"
if not exist "%JMETER_BIN%" (
  echo JMeter not found: %JMETER_BIN%
  echo Set JMETER_BIN to your jmeter.bat path and retry.
  pause
  exit /b 1
)
echo Running non-GUI step load test (10/30/50/100 threads, 30s each)...
call "%JMETER_BIN%" -n -t "yiqiba_step_load_cli.jmx" -l "result_non_gui_latest.jtl" -j "jmeter_non_gui_latest.log" -e -o "perf_non_gui_latest"
if errorlevel 1 (
  echo Test failed. See jmeter_non_gui_latest.log
  pause
  exit /b 1
)
echo Done. Report: perf_non_gui_latest\index.html
pause
