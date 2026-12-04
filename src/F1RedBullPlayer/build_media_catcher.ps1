$ErrorActionPreference = 'Stop'

$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$csFile = Join-Path $here 'F1MediaCatcher.cs'
$outExe = Join-Path $here 'F1MediaCatcher.exe'

$fw = 'C:\Windows\Microsoft.NET\Framework64\v4.0.30319'
$csc = Join-Path $fw 'csc.exe'

& $csc /nologo /target:winexe /optimize+ /out:$outExe `
  /r:System.dll /r:System.Drawing.dll `
  /r:"$fw\System.Runtime.dll" `
  /r:"$fw\System.Runtime.InteropServices.WindowsRuntime.dll" `
  /r:"C:\Windows\System32\WinMetadata\Windows.Foundation.winmd" `
  /r:"C:\Windows\System32\WinMetadata\Windows.Media.winmd" `
  /r:"C:\Windows\System32\WinMetadata\Windows.Storage.winmd" `
  $csFile

if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$h = (Get-FileHash -Path $outExe -Algorithm SHA256).Hash
Write-Output ("Built {0} (SHA-256: {1})" -f $outExe, $h)
