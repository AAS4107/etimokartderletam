# Windows kod imzalama (signtool). Gizli degerler ortam degiskeninden okunur:
#   WINDOWS_PFX_B64 (pfx dosyasinin base64'u), WINDOWS_PFX_PASS (pfx sifresi)
# Kullanim: .\paketleme\imzala.ps1 -Dosyalar dist\Etimokart.exe,cikti\Kurulum.exe
param([Parameter(Mandatory = $true)][string[]]$Dosyalar)
$ErrorActionPreference = "Stop"

if (-not $env:WINDOWS_PFX_B64) {
  Write-Host "::warning::WINDOWS_PFX_B64 secret'i yok: dosyalar IMZASIZ birakildi."
  exit 0
}
$pfx = Join-Path $env:RUNNER_TEMP "kod-imza.pfx"
[IO.File]::WriteAllBytes($pfx, [Convert]::FromBase64String($env:WINDOWS_PFX_B64))

$st = Get-ChildItem "C:\Program Files (x86)\Windows Kits\10\bin" -Recurse -Filter signtool.exe -ErrorAction SilentlyContinue |
  Where-Object { $_.FullName -match '\\x64\\' } | Sort-Object FullName | Select-Object -Last 1
if (-not $st) { throw "signtool.exe bulunamadi" }

$zamanSunuculari = @("http://timestamp.digicert.com", "http://timestamp.sectigo.com")
foreach ($f in $Dosyalar) {
  $tamam = $false
  foreach ($ts in $zamanSunuculari) {
    & $st.FullName sign /f $pfx /p $env:WINDOWS_PFX_PASS /fd SHA256 /tr $ts /td SHA256 /d "Etimokart" $f
    if ($LASTEXITCODE -eq 0) { $tamam = $true; break }
  }
  if (-not $tamam) { throw "Imza basarisiz: $f" }
  $s = Get-AuthenticodeSignature $f
  Write-Host "$f -> $($s.Status) | $($s.SignerCertificate.Subject)"
}
Remove-Item $pfx -Force
