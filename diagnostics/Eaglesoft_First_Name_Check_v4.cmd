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
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr h,StringBuilder b,int size);
  [DllImport("user32.dll")] static extern bool IsChild(IntPtr parent,IntPtr child);
  [DllImport("user32.dll", CharSet=CharSet.Unicode, SetLastError=true)] static extern IntPtr SendMessageTimeout(IntPtr h,uint msg,UIntPtr size,StringBuilder b,uint flags,uint timeout,out UIntPtr count);
  public static string Check(IntPtr win,IntPtr hit,uint pid,uint thread) {
    var caption=new StringBuilder(256);
    GetWindowText(win,caption,caption.Capacity);
    if (!System.Text.RegularExpressions.Regex.IsMatch(caption.ToString(), @"^Edit\s+TEST\s+\*TEST\s+\(\d+\)\s*$"))
      return "Fictional test record title not recognized.";
    Gui g=new Gui(); g.size=Marshal.SizeOf(typeof(Gui));
    if (!GetGUIThreadInfo(thread,ref g) || g.focus!=hit || !IsChild(win,hit) ||
        !Describe(hit,pid).StartsWith("WindowsForms10.EDIT.",StringComparison.OrdinalIgnoreCase) || GetForegroundWindow()!=win)
      return "Click inside First Name and leave the pointer there.";
    var value=new StringBuilder(6); UIntPtr count;
    if (SendMessageTimeout(hit,13,new UIntPtr(6),value,2,1000,out count)==IntPtr.Zero)
      return "Windows could not complete the field read.";
    return count.ToUInt64()==4 && value.ToString()=="TEST" ? "Fictional First Name matched." : "Field read completed; expected name did not match.";
  }
}
'@
Write-Host 'Eaglesoft First Name read check v4 - open the fictional TEST *TEST record.'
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
Write-Host ('Result: '+[FieldProbe]::Check($win,$hit,$appId,$thread))
} catch {Write-Host ('Result: Check could not complete ('+$_.Exception.GetType().Name+').')}
