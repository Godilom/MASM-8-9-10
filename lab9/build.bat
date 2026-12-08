@echo off
rem Build from "x86 Native Tools Command Prompt for VS"
ml /c /coff delblanks.asm
link /DLL /DEF:delblanks.def /SUBSYSTEM:WINDOWS delblanks.obj
ml /c /coff lab9.asm
link /SUBSYSTEM:CONSOLE lab9.obj kernel32.lib delblanks.lib
lab9.exe
echo Exit code: %ERRORLEVEL%
