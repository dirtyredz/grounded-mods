' Starts auto-inject-ue4ss.ps1 with no window. Arguments are passed through
' (Startup shortcut: none = keep watching; "Play Grounded (QoL)" shortcut: -Once -LaunchGame).
Dim fso, here, args, i
Set fso = CreateObject("Scripting.FileSystemObject")
here = fso.GetParentFolderName(WScript.ScriptFullName)
args = ""
For i = 0 To WScript.Arguments.Count - 1
  args = args & " " & WScript.Arguments(i)
Next
CreateObject("WScript.Shell").Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ & here & "\auto-inject-ue4ss.ps1""" & args, 0, False
