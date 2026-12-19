' run_hidden.vbs - launch a PowerShell script with no visible window.
' Windows 11 defaults to Windows Terminal, which ignores -WindowStyle Hidden;
' WScript.Shell.Run with window style 0 is the reliable way to stay invisible.
' Usage: wscript run_hidden.vbs <script.ps1> [args...]
Option Explicit
Dim sh, cmd, i
Set sh = CreateObject("WScript.Shell")
If WScript.Arguments.Count = 0 Then WScript.Quit 1
cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & WScript.Arguments(0) & """"
For i = 1 To WScript.Arguments.Count - 1
    cmd = cmd & " """ & WScript.Arguments(i) & """"
Next
sh.Run cmd, 0, False
