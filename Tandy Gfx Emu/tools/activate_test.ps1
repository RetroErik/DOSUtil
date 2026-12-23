# Activate only a verified project test window before sending a hardware key.
# By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
param([Parameter(Mandatory=$true)][long]$Window,
      [Parameter(Mandatory=$true)][uint32]$ProcessId)
$ErrorActionPreference='Stop'
$p=Get-CimInstance Win32_Process -Filter "ProcessId=$ProcessId"
if ($p.Name -ne '86Box.exe' -or $p.CommandLine -notlike '*Tandy Gfx Emu*') {
    throw 'Not a project test emulator'
}
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class TgeWindowActivation {
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
    [DllImport("kernel32.dll")] static extern uint GetCurrentThreadId();
    [DllImport("user32.dll")] static extern bool AttachThreadInput(uint a, uint b, bool attach);
    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);
    public static void Activate(long handle, uint expected) {
        IntPtr h = new IntPtr(handle);
        uint process;
        GetWindowThreadProcessId(h, out process);
        if (process != expected) throw new Exception("Window process mismatch");
        uint foreground = GetWindowThreadProcessId(GetForegroundWindow(), out process);
        uint current = GetCurrentThreadId();
        bool attached = foreground != current && AttachThreadInput(current, foreground, true);
        try { SetForegroundWindow(h); }
        finally { if (attached) AttachThreadInput(current, foreground, false); }
        if (GetForegroundWindow() != h) throw new Exception("Window activation failed; no input sent");
    }
}
'@
[TgeWindowActivation]::Activate($Window,$ProcessId)
