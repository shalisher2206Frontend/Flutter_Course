# build_release.ps1 - Practice 14: from source code to an APK you can send to a phone.
# Double-click build_release.bat (it runs this file). Every step stops with a clear
# message if something is wrong, so you can fix it and simply run it again.

$ErrorActionPreference = 'Continue'
Set-Location -Path $PSScriptRoot

function Step([string]$text) {
    Write-Host ''
    Write-Host "==> $text" -ForegroundColor Cyan
}

function Fail([string]$text) {
    Write-Host ''
    Write-Host "STOPPED: $text" -ForegroundColor Red
    Read-Host 'Press Enter to close'
    exit 1
}

function Find-Keytool {
    $candidates = @()
    if ($env:JAVA_HOME) { $candidates += (Join-Path $env:JAVA_HOME 'bin\keytool.exe') }
    $candidates += 'C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe'
    $candidates += (Join-Path $env:LOCALAPPDATA 'Programs\Android Studio\jbr\bin\keytool.exe')
    foreach ($c in $candidates) { if (Test-Path $c) { return $c } }
    $cmd = Get-Command keytool -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    Fail "keytool not found. Run 'flutter doctor -v', look for the Java binary path, and set JAVA_HOME to that JDK folder."
}

# 0. Is this a Flutter project?
if (-not (Test-Path 'pubspec.yaml')) { Fail "Put this script in the project folder (next to pubspec.yaml)." }
if (-not (Test-Path 'env\prod.json')) { Fail "env\prod.json is missing." }

# 1. Gradle downloads Android libraries from dl.google.com. No connection = the error you saw.
Step 'Checking the connection to dl.google.com'
$online = Test-NetConnection dl.google.com -Port 443 -InformationLevel Quiet -WarningAction SilentlyContinue
if (-not $online) {
    Fail ("dl.google.com is not reachable from this laptop. Try, then run again:`n" +
          "  - ipconfig /flushdns`n" +
          "  - turn the VPN off (or on)`n" +
          "  - connect to another network, e.g. your phone's hotspot`n" +
          "  - set DNS to 8.8.8.8 / 1.1.1.1 in the Wi-Fi adapter settings")
}
Write-Host 'OK'

# 2. The upload key. Created once, outside the project; key.properties points to it.
$keyProps = Join-Path $PSScriptRoot 'android\key.properties'
$jks = Join-Path $env:USERPROFILE 'upload-keystore.jks'
$keytool = Find-Keytool

if (-not (Test-Path $keyProps)) {
    Step 'No android\key.properties yet: setting up your upload key'
    if (-not (Test-Path $jks)) {
        Write-Host 'keytool will ask for a password (twice) and your name and organisation.'
        Write-Host 'Type them yourself. Save the password in a password manager.'
        & $keytool -genkey -v -keystore $jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path $jks)) { Fail 'keytool did not create the key.' }
    } else {
        Write-Host "Using the key you already have: $jks"
    }

    $secure = Read-Host 'Type the key password once more (it is written to android\key.properties, which git ignores)' -AsSecureString
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    $plain = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)

    & $keytool -list -keystore $jks -storepass $plain -alias upload *> $null
    if ($LASTEXITCODE -ne 0) { Fail "That password does not open $jks. Run the script again." }

    $storeFile = $jks -replace '\\', '/'
    @(
        "storePassword=$plain",
        "keyPassword=$plain",
        'keyAlias=upload',
        "storeFile=$storeFile"
    ) | Set-Content -Path $keyProps -Encoding ASCII
    $plain = $null
    Write-Host 'Wrote android\key.properties.' -ForegroundColor Green
    Write-Host "IMPORTANT: copy $jks somewhere that is not this laptop (Drive, USB). Lose it = no updates." -ForegroundColor Yellow
}

# 3. Build: release, one APK per CPU type, obfuscated, symbols kept, production host.
Step 'flutter pub get'
flutter pub get
if ($LASTEXITCODE -ne 0) { Fail 'flutter pub get failed (see above).' }

Step 'Building the release APKs (the first run can take 5-10 minutes)'
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json -P force-version-code-ignoring-abi=true
if ($LASTEXITCODE -ne 0) { Fail 'flutter build apk failed. Scroll up for the first "What went wrong" and send it to Claude.' }

# 4. Archive the phone APK together with the symbols of THIS build.
$apk = 'build\app\outputs\flutter-apk\app-arm64-v8a-release.apk'
if (-not (Test-Path $apk)) { Fail "The build finished but $apk is missing." }
$version = (Select-String -Path 'pubspec.yaml' -Pattern '^version:\s*(\S+)').Matches[0].Groups[1].Value
$dest = Join-Path 'releases' $version
New-Item -ItemType Directory -Force -Path (Join-Path $dest 'symbols') | Out-Null
Copy-Item $apk $dest -Force
Copy-Item 'build\symbols\*' (Join-Path $dest 'symbols') -Recurse -Force

# 5. Show what came out and who signed it.
Step 'Done'
Get-ChildItem 'build\app\outputs\flutter-apk\*.apk' | ForEach-Object {
    '{0,-36} {1,6:N1} MB' -f $_.Name, ($_.Length / 1MB)
}
Write-Host ''
Write-Host 'Signed by (must be YOUR name, not "Android Debug"):'
& $keytool -printcert -jarfile $apk | Select-Object -First 8
$final = (Resolve-Path (Join-Path $dest 'app-arm64-v8a-release.apk')).Path
Write-Host ''
Write-Host "Send THIS file to the phone: $final" -ForegroundColor Green
explorer.exe (Resolve-Path $dest).Path
Read-Host 'Press Enter to close'
