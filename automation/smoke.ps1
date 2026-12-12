param([Parameter(Mandatory)]$Context)

if (-not $Context.PackagePath -or -not (Test-Path -LiteralPath $Context.PackagePath)) { throw 'The staged marker input is missing in the guest.' }
$text = Get-Content -LiteralPath $Context.PackagePath -Raw
if ($text -notlike 'SubZeroDev.Automation caller input *') { throw 'The staged marker input has unexpected content.' }
Save-DesktopScreenshot (Join-Path $Context.OutputPath 'desktop.png')
[pscustomobject]@{
    AccountName = [Environment]::UserName
    Desktop = (Get-Process -Id $PID).SessionId
    MarkerSha256 = (Get-FileHash -LiteralPath $Context.PackagePath -Algorithm SHA256).Hash
}
