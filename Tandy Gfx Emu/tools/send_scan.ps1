# By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
# Send one hardware scan code to the observed, foreground 86Box window.
# WinApp's virtual-key transport omits wScan, which 86Box ignores.
param(
    [Parameter(Mandatory=$true)][long]$Window,
    [Parameter(Mandatory=$true)][uint32]$ProcessId,
    [ValidateRange(1,127)][int]$ScanCode = 46,
    [ValidateRange(20,5000)][int]$HoldMs = 120,
    [switch]$PauseKey
)
$ErrorActionPreference = 'Stop'
if ((Get-Process -Id $ProcessId).ProcessName -ne '86Box') {
    throw 'The selected process is not 86Box.'
}
Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Threading;
public static class TgeScanInput {
    [StructLayout(LayoutKind.Sequential)]
    struct KeyInput {
        public ushort Vk, Scan;
        public uint Flags, Time;
        public UIntPtr Extra;
    }
    [StructLayout(LayoutKind.Explicit, Size=40)]
    struct Input {
        [FieldOffset(0)] public uint Type;
        [FieldOffset(8)] public KeyInput Key;
    }
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr window, out uint process);
    [DllImport("user32.dll", SetLastError=true)] static extern uint SendInput(uint count, Input[] input, int size);
    public static void Press(long handle, uint expectedProcess, ushort scan, int holdMs, bool pause) {
        IntPtr window = new IntPtr(handle);
        uint process;
        GetWindowThreadProcessId(window, out process);
        if (process != expectedProcess || GetForegroundWindow() != window)
            throw new InvalidOperationException("The observed 86Box window must be foreground; no input sent.");
        Input down = new Input { Type=1, Key=new KeyInput {
            Vk=(ushort)(pause ? 0x13 : 0), Scan=(ushort)(pause ? 0x45 : scan),
            Flags=(uint)(pause ? 0 : 8)
        }};
        Input up = down;
        up.Key.Flags |= 2;
        if (SendInput(1, new Input[] { down }, 40) != 1)
            throw new Win32Exception(Marshal.GetLastWin32Error());
        try { Thread.Sleep(holdMs); }
        finally {
            if (SendInput(1, new Input[] { up }, 40) != 1)
                throw new Win32Exception(Marshal.GetLastWin32Error());
        }
        if (GetForegroundWindow() != window)
            throw new InvalidOperationException("Foreground changed during the press; the key was released.");
    }
}
'@
[TgeScanInput]::Press($Window, $ProcessId, [ushort]$ScanCode, $HoldMs, $PauseKey.IsPresent)
Write-Output ('Sent {0} to 86Box PID {1}.' -f $(if ($PauseKey) {'Pause'} else {'scan {0:X2}h' -f $ScanCode}), $ProcessId)
