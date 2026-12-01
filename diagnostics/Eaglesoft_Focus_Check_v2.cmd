@echo off
setlocal
set "REFERRAL_CHECK_FILE=%~f0"
powershell.exe -NoProfile -STA -Command "$s=[IO.File]::ReadAllText($env:REFERRAL_CHECK_FILE); & ([scriptblock]::Create(($s -split '(?m)^# POWERSHELL START\r?$',2)[1]))"
pause
exit /b
# POWERSHELL START
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class ReferralFocus {
    [DllImport("user32.dll")] public static extern short GetAsyncKeyState(int key);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr handle, out uint process);
}
'@
Write-Host 'Eaglesoft referral focus check v2'
Write-Host 'Open Edit Person or Edit Patient for a fictional patient on this Windows desktop.'
[void](Read-Host 'When ready, press Enter here, then click once INSIDE First Name. You have 60 seconds')
$console = [ReferralFocus]::GetForegroundWindow()
$timer = [Diagnostics.Stopwatch]::StartNew()
$wasDown = $false
do {
    $down = [ReferralFocus]::GetAsyncKeyState(1) -lt 0
    $window = [ReferralFocus]::GetForegroundWindow()
    if ($wasDown -and !$down -and $window -ne $console -and $window -ne [IntPtr]::Zero) { break }
    $wasDown = $down
    Start-Sleep -Milliseconds 20
} while ($timer.Elapsed.TotalSeconds -lt 60)
if ($timer.Elapsed.TotalSeconds -ge 60) { Write-Host 'Result: No click detected outside the helper on this desktop.'; return }
Start-Sleep -Milliseconds 250
if ([ReferralFocus]::GetForegroundWindow() -ne $window) { Write-Host 'Result: Active window changed after click.'; return }
[uint32]$processId = 0
[void][ReferralFocus]::GetWindowThreadProcessId($window,[ref]$processId)
$app = (Get-Process -Id $processId).ProcessName
if ($app -in @('mstsc','msrdc','wfica32','CDViewer')) { Write-Host 'Result: Click reached a remote-session viewer. Run this check inside the Eaglesoft session.'; return }
$element = [System.Windows.Automation.AutomationElement]::FocusedElement
if ($null -eq $element) { Write-Host 'Result: Windows did not expose a focused control.'; return }
$type = $element.Current.ControlType.ProgrammaticName
$match = $false
$node = $element
for ($level = 0; $null -ne $node -and $level -lt 64; $level++) {
    if ($node.Current.ProcessId -ne $processId) { break }
    if ($node.Current.ControlType -eq [System.Windows.Automation.ControlType]::Window -or $node.Current.NativeWindowHandle -ne 0 -and $node.Current.ClassName -eq '#32770') {
        if ($node.Current.Name -match '\bEdit\s+(Person|Patient)\b') { $match = $true; break }
    }
    $node = [System.Windows.Automation.TreeWalker]::RawViewWalker.GetParent($node)
}
$same = $element.Current.ProcessId -eq $processId
$valuePattern = $element.GetCurrentPropertyValue([System.Windows.Automation.AutomationElement]::IsValuePatternAvailableProperty)
$textPattern = $element.GetCurrentPropertyValue([System.Windows.Automation.AutomationElement]::IsTextPatternAvailableProperty)
Write-Host "Result: App=$app | Same process=$same | Edit dialog recognized=$match | Control=$type | Value pattern=$valuePattern | Text pattern=$textPattern"
