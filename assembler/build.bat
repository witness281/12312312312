@echo off
nasm -f win32 counter.asm -o counter.obj
golink counter.obj /console /entry:_start