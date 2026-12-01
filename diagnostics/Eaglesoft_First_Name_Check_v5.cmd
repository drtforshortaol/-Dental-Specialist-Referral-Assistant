@echo off
setlocal
set "REF_CHECK=%~f0"
powershell.exe -NoProfile -STA -Command "$s=[IO.File]::ReadAllText($env:REF_CHECK); & ([scriptblock]::Create(($s -split '(?m)^# BEGIN CHECK\r?$',2)[1]))"
pause
exit /b
# BEGIN CHECK
$ErrorActionPreference='Stop'
try {
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;

public static class FieldProbe {
    private const int LeftMouseButton = 1;
    private const uint ReadWindowText = 0x000D;
    private const uint AbortIfHung = 0x0002;

    [StructLayout(LayoutKind.Sequential)]
    private struct Point { public int x, y; }

    [DllImport("user32.dll")] private static extern short GetAsyncKeyState(int key);
    [DllImport("user32.dll")] private static extern bool GetCursorPos(out Point point);
    [DllImport("user32.dll")] private static extern IntPtr WindowFromPoint(Point point);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr window, out uint processId);
    [DllImport("user32.dll", CharSet=CharSet.Unicode)]
    private static extern int GetWindowText(IntPtr window, StringBuilder title, int capacity);
    [DllImport("user32.dll", CharSet=CharSet.Unicode)]
    private static extern int GetClassName(IntPtr window, StringBuilder name, int capacity);
    [DllImport("user32.dll")] private static extern bool IsChild(IntPtr parent, IntPtr child);
    [DllImport("user32.dll", CharSet=CharSet.Unicode, SetLastError=true)]
    private static extern IntPtr SendMessageTimeout(IntPtr window, uint message, UIntPtr size,
        StringBuilder text, uint flags, uint timeout, out UIntPtr count);

    public static bool ButtonDown() {
        return GetAsyncKeyState(LeftMouseButton) < 0;
    }

    public static IntPtr ControlAtPointer() {
        Point point;
        return GetCursorPos(out point) ? WindowFromPoint(point) : IntPtr.Zero;
    }

    public static string Check(IntPtr dialog, IntPtr control, uint eaglesoftProcess) {
        var title = new StringBuilder(256);
        GetWindowText(dialog, title, title.Capacity);
        if (!Regex.IsMatch(title.ToString(), @"^Edit\s+TEST\s+\*TEST\s+\(\d+\)\s*$"))
            return "Foreground window is not the fictional TEST *TEST edit dialog.";

        uint controlProcess;
        if (GetWindowThreadProcessId(control, out controlProcess) == 0 ||
            controlProcess != eaglesoftProcess || !IsChild(dialog, control))
            return "The click did not resolve to a control inside the fictional edit dialog.";

        var controlClass = new StringBuilder(128);
        GetClassName(control, controlClass, controlClass.Capacity);
        if (!Regex.IsMatch(controlClass.ToString(), @"^(Edit|WindowsForms\d+\.EDIT(?:\..*)?)$",
            RegexOptions.IgnoreCase))
            return "The click reached the fictional dialog, but did not resolve to an edit box.";

        if (GetForegroundWindow() != dialog)
            return "The foreground changed before the field read.";

        // Only compare the short expected test value. Never echo the buffer.
        var text = new StringBuilder(6);
        UIntPtr count;
        if (SendMessageTimeout(control, ReadWindowText, new UIntPtr(6), text, AbortIfHung, 1000, out count)
            == IntPtr.Zero)
            return "Windows did not complete the edit-box read.";

        return count.ToUInt64() == 4 && text.ToString() == "TEST" ?
            "Fictional First Name matched." : "Edit box read completed, but the expected test name did not match.";
    }
}
'@
Write-Host 'Eaglesoft First Name read check v5'
Write-Host 'Open the fictional TEST *TEST record in Eaglesoft.'
[void](Read-Host 'Press Enter here to start the check')
Write-Host 'Click directly in the First Name box within 60 seconds.'

$timer = [Diagnostics.Stopwatch]::StartNew()
$wasDown = [FieldProbe]::ButtonDown()
$clickedControl = [IntPtr]::Zero
while ($timer.Elapsed.TotalSeconds -lt 60) {
    $down = [FieldProbe]::ButtonDown()
    if ($down -and !$wasDown) {
        $clickedControl = [FieldProbe]::ControlAtPointer()
    }
    if (!$down -and $wasDown -and $clickedControl -ne [IntPtr]::Zero) {
        $dialog = [FieldProbe]::GetForegroundWindow()
        [uint32]$appId = 0
        if ([FieldProbe]::GetWindowThreadProcessId($dialog, [ref]$appId) -ne 0) {
            $app = Get-Process -Id $appId -ErrorAction SilentlyContinue
            if ($app.ProcessName -eq 'Eaglesoft') {
                Write-Host ('Result: ' + [FieldProbe]::Check($dialog, $clickedControl, $appId))
                return
            }
        }
        $clickedControl = [IntPtr]::Zero
    }
    $wasDown = $down
    Start-Sleep -Milliseconds 15
}
Write-Host 'Result: No click in an active Eaglesoft window was detected within 60 seconds.'
} catch {
    Write-Host ('Result: Check could not complete (' + $_.Exception.GetType().Name + ').')
}
