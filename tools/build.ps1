param([switch]$Android,[switch]$TestsOnly)
$ErrorActionPreference='Stop'
. "$PSScriptRoot\portable.ps1" -SetupOnly -Android:$Android
function Invoke-LabGodot([string]$Task,[string[]]$Options) {
    $log="$root\work\$Task.log"
    $process=Start-Process -FilePath $godot -ArgumentList $Options -WindowStyle Hidden -PassThru -RedirectStandardOutput $log -RedirectStandardError "$log.err"
    $process.WaitForExit()
    $errors=Get-Content "$log.err"
    $errors | Write-Output
    $unhandled=$errors | Where-Object {$_ -match 'SCRIPT ERROR|ERROR:' -and $_ -notmatch 'EditorSettings not instantiated yet when getting setting "export/android/shutdown_adb_on_exit"'}
    if($process.ExitCode -or $unhandled){throw "Godot failed: $Task. See $log and $log.err"}
}
& $python tools/validate.py
if($LASTEXITCODE){throw 'Manifest failure'}
& $python -m unittest discover -s tests
if($LASTEXITCODE){throw 'Host regression'}
Invoke-LabGodot 'import' @('--headless','--path','client','--editor','--import','--quit')
Invoke-LabGodot 'native' @('--headless','--path','client','--script','res://tests/run_all.gd')
if(!(Select-String -Path work/native.log -Pattern 'Native checks: \d+, failures: 0')){throw 'Missing native result'}
Get-Content work/native.log
Invoke-LabGodot 'roster' @('--headless','--path','client','--script','res://tests/test_roster.gd')
if(!(Select-String -Path work/roster.log -Pattern 'Roster checks: \d+, failures: 0')){throw 'Missing roster result'}
Get-Content work/roster.log
Invoke-LabGodot 'headwear' @('--headless','--path','client','--script','res://tests/test_headwear.gd')
if(!(Select-String -Path work/headwear.log -Pattern 'Headwear checks: \d+, failures: 0')){throw 'Missing headwear result'}
Get-Content work/headwear.log
foreach($suite in @('training','market','routes','expedition','campus','residence')){
    Invoke-LabGodot $suite @('--headless','--path','client','--script',"res://tests/test_$suite.gd")
    if(!(Select-String -Path "work/$suite.log" -Pattern "$suite checks: \d+, failures: 0")){throw "Missing $suite result"}
    Get-Content "work/$suite.log"
}
if($TestsOnly){return}
Invoke-LabGodot 'smoke' @('--path','client','--quit-after','260','--','--smoke')
if(!(Select-String -Path work/smoke.log -SimpleMatch 'WINDOW SMOKE true desktop=true')){throw 'Desktop smoke failed'}
Invoke-LabGodot 'windows' @('--headless','--path','client','--export-debug','"Windows Desktop"','../build/Zipangu.exe')
Invoke-LabGodot 'linux' @('--headless','--path','client','--export-debug','"Linux Desktop"','../build/Zipangu.x86_64')
$export=Start-Process -FilePath "$root\build\Zipangu.console.exe" -RedirectStandardOutput "$root\work\export.log" -RedirectStandardError "$root\work\export.err" -ArgumentList @('--quit-after','260','--','--smoke') -WindowStyle Hidden -Wait -PassThru
if($export.ExitCode -or !(Select-String -Path work/export.log -SimpleMatch 'WINDOW SMOKE true desktop=true')){throw 'Windows export smoke failed'}
Get-FileHash build/Zipangu.exe,build/Zipangu.x86_64
if($Android){
    & $python tools/stage_android.py $templates
    if($LASTEXITCODE){throw 'Android plugin staging failed'}
    Invoke-LabGodot 'android' @('--headless','--path','client','--export-debug','"Android Debug"','../build/zipangu-debug.apk')
    $tools="$env:ANDROID_HOME\build-tools\36.1.0"
    $apk='build/zipangu-debug.apk'
    & "$tools\apksigner.bat" verify --verbose $apk
    if($LASTEXITCODE){throw 'APK signature failure'}
    $meta=& "$tools\aapt.exe" dump badging $apk
    if($LASTEXITCODE -or $meta -notcontains "native-code: 'arm64-v8a'" -or ($meta -match 'uses-permission.*(INTERNET|EXTERNAL_STORAGE)')){throw 'APK ABI or permissions mismatch'}
    $manifest=& "$tools\aapt.exe" dump xmltree $apk AndroidManifest.xml
    if(!($manifest -match 'org.godotengine.plugin.v2.ZipanguDisplay')){throw 'Missing plugin manifest entry'}
    & $python tools/audit_apk.py $apk
    if($LASTEXITCODE){throw 'APK audit failed'}
    Get-FileHash $apk
}
