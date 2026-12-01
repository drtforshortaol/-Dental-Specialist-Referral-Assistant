@echo off
setlocal
set "REF_CHECK=%~f0"
powershell.exe -NoProfile -STA -Command "$s=[IO.File]::ReadAllText($env:REF_CHECK); & ([scriptblock]::Create(($s -split '(?m)^# BEGIN CHECK\r?$',2)[1]))"
pause
exit /b
# BEGIN CHECK
$ErrorActionPreference='Stop'
try {
Add-Type -AssemblyName UIAutomationClient,UIAutomationTypes,WindowsBase
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;
public static class FieldProbe {
  [StructLayout(LayoutKind.Sequential)] public struct Point { public int x,y; }
  [StructLayout(LayoutKind.Sequential)] public struct Rect { public int l,t,r,b; }
  [StructLayout(LayoutKind.Sequential)] public struct Gui { public int size, flags; public IntPtr active,focus,capture,menu,move,caret; public Rect rect; }
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h,out uint pid);
  [DllImport("user32.dll")] public static extern bool GetGUIThreadInfo(uint thread,ref Gui info);
  [DllImport("user32.dll")] public static extern bool GetCursorPos(out Point p);
  [DllImport("user32.dll")] public static extern IntPtr WindowFromPoint(Point p);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr h,StringBuilder b,int n);
  public static string Describe(IntPtr h,uint expected) {
    uint pid; if(h==IntPtr.Zero || GetWindowThreadProcessId(h,out pid)==0 || pid!=expected) return "unavailable";
    var b=new StringBuilder(256); return GetClassName(h,b,b.Capacity)>0 ? b.ToString() : "unknown";
  }
  public static string FocusClass(uint thread,uint pid) {
    Gui g=new Gui(); g.size=Marshal.SizeOf(typeof(Gui)); return GetGUIThreadInfo(thread,ref g) ? Describe(g.focus,pid) : "unavailable";
  }
}
'@
Write-Host 'Eaglesoft First Name control check v3 - use a fictional patient.'
[void](Read-Host 'Press Enter here, click inside First Name, and leave the mouse there for 3 seconds')
$until=[DateTime]::UtcNow.AddSeconds(60)
do {
  Start-Sleep -Milliseconds 200
  $win=[FieldProbe]::GetForegroundWindow()
  [uint32]$appId=0
  $thread=[FieldProbe]::GetWindowThreadProcessId($win,[ref]$appId)
  $app=Get-Process -Id $appId -ErrorAction SilentlyContinue
  if($app.ProcessName -eq 'Eaglesoft'){break}
} while([DateTime]::UtcNow -lt $until)
if($app.ProcessName -ne 'Eaglesoft'){Write-Host 'Result: Eaglesoft did not become active.';return}
Start-Sleep -Seconds 3
if([FieldProbe]::GetForegroundWindow() -ne $win){Write-Host 'Result: Active window changed.';return}
$p=New-Object FieldProbe+Point
if(![FieldProbe]::GetCursorPos([ref]$p)){Write-Host 'Result: Pointer unavailable.';return}
$hit=[FieldProbe]::WindowFromPoint($p)
$pointer=[FieldProbe]::Describe($hit,$appId)
$focus=[FieldProbe]::FocusClass($thread,$appId)
$kind='unavailable'
$v=$false
$t=$false
if($pointer -ne 'unavailable'){
  $point=New-Object System.Windows.Point -ArgumentList $p.x,$p.y
  $el=[System.Windows.Automation.AutomationElement]::FromPoint($point)
  if($el -and $el.Current.ProcessId -eq $appId){
    $kind=$el.Current.ControlType.ProgrammaticName
    $v=$el.GetCurrentPropertyValue([System.Windows.Automation.AutomationElement]::IsValuePatternAvailableProperty)
    $t=$el.GetCurrentPropertyValue([System.Windows.Automation.AutomationElement]::IsTextPatternAvailableProperty)
  }
}
Write-Host "Result: Focus class=$focus | Pointer class=$pointer | Pointer control=$kind | Value pattern=$v | Text pattern=$t"
} catch {Write-Host ('Result: Check could not complete ('+$_.Exception.GetType().Name+').')}
