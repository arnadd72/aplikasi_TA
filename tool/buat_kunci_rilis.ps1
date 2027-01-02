# Membuat kunci rilis SIPADI dan android/key.properties. Jalankan sekali, di terminal sendiri:
#   powershell -ExecutionPolicy Bypass -File tool\buat_kunci_rilis.ps1
# Sandi diketik tersembunyi. SIPADI_SANDI hanya dipakai untuk uji otomatis.
param(
    [string]$Kunci = (Join-Path $env:USERPROFILE 'kunci-sipadi.jks'),
    [string]$Berkas = (Join-Path $PSScriptRoot '..\android\key.properties')
)
$ErrorActionPreference = 'Stop'

foreach ($b in $Kunci, $Berkas) {
    if (Test-Path -LiteralPath $b) {
        throw "Sudah ada: $b. Tidak ditimpa, karena kunci yang hilang tidak bisa dibuat ulang."
    }
}
$keytool = (Get-Command keytool -ErrorAction SilentlyContinue).Source
if (-not $keytool -and $env:JAVA_HOME) { $keytool = Join-Path $env:JAVA_HOME 'bin\keytool.exe' }
if (-not $keytool) { throw 'keytool tidak ditemukan. Isi JAVA_HOME dengan folder jbr milik Android Studio.' }

function Read-Sandi($tanya) {
    $a = Read-Host $tanya -AsSecureString
    [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($a))
}

$sandi = $env:SIPADI_SANDI
if (-not $sandi) {
    $sandi = Read-Sandi 'Sandi kunci (minimal 8 karakter)'
    if ($sandi -cne (Read-Sandi 'Ketik sekali lagi')) { throw 'Kedua sandi tidak sama.' }
}
# key.properties dibaca Java sebagai Latin-1 dan membuang spasi di awal.
if ($sandi -cnotmatch '^[!-~][ -~]{7,}$') {
    throw 'Sandi minimal 8 karakter, huruf/angka/tanda baca biasa, tidak diawali spasi.'
}

$env:SIPADI_SANDI = $sandi
try {
    & $keytool -genkeypair -keystore $Kunci -alias sipadi -keyalg RSA -keysize 2048 -validity 10000 `
        -dname 'CN=SIPADI, C=ID' -storepass:env SIPADI_SANDI -keypass:env SIPADI_SANDI
    if ($LASTEXITCODE -ne 0) { throw 'keytool gagal membuat kunci.' }

    $isi = $sandi.Replace('\', '\\')
    $jalur = (Resolve-Path -LiteralPath $Kunci).Path.Replace('\', '/')
    $teks = "storeFile=$jalur`nstorePassword=$isi`nkeyAlias=sipadi`nkeyPassword=$isi`n"
    $tujuan = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Berkas)
    [IO.File]::WriteAllText($tujuan, $teks, (New-Object Text.UTF8Encoding $false))

    Write-Host "`nKunci dibuat: $jalur"
    Write-Host 'Salin berkas itu dan sandinya ke dua tempat lain. Kalau hilang, aplikasi petani tidak bisa diperbarui.'
    Write-Host "`nSHA-1 untuk OAuth client di Google Cloud (bukan rahasia):"
    & $keytool -list -v -keystore $Kunci -alias sipadi -storepass:env SIPADI_SANDI |
        Select-String 'SHA1:' | ForEach-Object { $_.Line.Trim() }
} finally {
    Remove-Item Env:SIPADI_SANDI -ErrorAction SilentlyContinue
}
