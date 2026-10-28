$ErrorActionPreference = 'Stop'
$sourceDirectory = 'C:\Users\rezaa\AppData\Local\Microsoft\Windows\Fonts'
$fontRegistry = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class TerminalFontInstall {
 [DllImport("gdi32.dll", CharSet=CharSet.Unicode)] public static extern int AddFontResourceEx(string file, uint flags, IntPtr reserved);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr SendMessageTimeout(IntPtr hwnd, uint msg, UIntPtr wp, IntPtr lp, uint flags, uint timeout, out UIntPtr result);
}
'@
foreach ($style in @('Regular', 'Bold', 'Italic', 'BoldItalic')) {
    $file = 'CaskaydiaCoveNerdFontMono-' + $style + '.ttf'
    $destination = Join-Path 'C:\Windows\Fonts' $file
    Copy-Item -LiteralPath (Join-Path $sourceDirectory $file) -Destination $destination -Force
    New-ItemProperty -Path $fontRegistry -Name ('CaskaydiaCove NFM ' + $style + ' (TrueType)') -Value $file -PropertyType String -Force | Out-Null
    if ([TerminalFontInstall]::AddFontResourceEx($destination, 0, [IntPtr]::Zero) -eq 0) { throw "Font registration failed: $file" }
}
[UIntPtr]$result = [UIntPtr]::Zero
[TerminalFontInstall]::SendMessageTimeout([IntPtr]65535, 0x001D, [UIntPtr]::Zero, [IntPtr]::Zero, 2, 1000, [ref]$result) | Out-Null
