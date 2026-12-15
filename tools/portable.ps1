param([switch]$Android,[switch]$SetupOnly,[switch]$NativeTools)
$ErrorActionPreference='Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
$root=(Get-Location).Path
$kit="$root\work\kit"
$pin=Get-Content toolchain.lock.json -Raw | ConvertFrom-Json
New-Item -ItemType Directory -Force -Path $kit,"work\tmp","build","work\user" | Out-Null
$env:TMP="$root\work\tmp"
$env:TEMP=$env:TMP
$env:JAVA_HOME="$kit\jdk-17.0.21.1+2"
$env:ANDROID_HOME="$root\work\sdk"
$env:ANDROID_USER_HOME="$root\work\user"
$env:GRADLE_USER_HOME="$root\work\gradle"
$env:PATH="$kit\python;$env:JAVA_HOME\bin;$env:ANDROID_HOME\platform-tools;$env:PATH"
$env:PYTHONUTF8='1'
$godot="$kit\godot\Godot_v4.8-stable_win64_console.exe"
$python="$kit\python\python.exe"
function Get-ZipanguArchive($Url,$Digest,$Destination,$Filter='*'){
    $archive="$kit\$Digest.zip"
    if(!(Test-Path -LiteralPath $archive)){
        & curl.exe -fLSs --retry 3 -o "$archive.part" $Url
        if($LASTEXITCODE){throw "Download failed: $Url"}
        Move-Item -LiteralPath "$archive.part" -Destination $archive
    }
    if((Get-FileHash -LiteralPath $archive).Hash -ne $Digest){throw "Checksum mismatch: $archive"}
    New-Item -ItemType Directory -Force -Path $Destination | Out-Null
    if($Filter -eq '*'){
        & tar.exe -xf $archive -C $Destination
    } else {
        & tar.exe -xf $archive -C $Destination --strip-components 1 @Filter
    }
    if($LASTEXITCODE){throw "Extraction failed: $archive"}
}
if(!(Test-Path $python)){
    Get-ZipanguArchive 'https://www.python.org/ftp/python/3.12.10/python-3.12.10-embed-amd64.zip' $pin.python_embed_sha256 "$kit\python"
}
Set-Content -Encoding ascii "$kit\python\python312._pth" @('python312.zip','.','..\..\..')
$base='https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable'
if(!(Test-Path $godot)){
    Get-ZipanguArchive ($base+'_win64.exe.zip') $pin.win64_sha256 "$kit\godot"
}
if(!(Test-Path "$kit\godot\_sc_")){New-Item -ItemType File "$kit\godot\_sc_" | Out-Null}
$templates="$kit\godot\editor_data\export_templates\4.8.stable"
if(!(Test-Path "$templates\android_source.zip") -or !(Test-Path "$templates\windows_debug_x86_64.exe")){
    Get-ZipanguArchive ($base+'_export_templates.tpz') $pin.templates_sha256 $templates @('templates/android*','templates/*x86_64*','templates/version.txt')
}
if($Android -or $NativeTools){
    if(!(Test-Path "$env:JAVA_HOME\bin\java.exe")){
        Get-ZipanguArchive 'https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.21.1%2B2/OpenJDK17U-jdk_x64_windows_hotspot_17.0.21.1_2.zip' $pin.android.jdk_sha256 $kit
    }
    $cli="$env:ANDROID_HOME\cmdline-tools\latest"
    if(!(Test-Path "$cli\bin\sdkmanager.bat")){
        Get-ZipanguArchive 'https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip' $pin.android.cli_sha256 $cli @('cmdline-tools/*')
    }
    $packages=@('platform-tools','platforms;android-36','build-tools;36.1.0')
    if($NativeTools){$packages+=@('ndk;29.0.14206865','cmake;3.22.1')}
    foreach($package in $packages){
        if(!(Test-Path "$env:ANDROID_HOME\$($package.Replace(';','\'))\source.properties")){
            & "$cli\bin\sdkmanager.bat" "--sdk_root=$env:ANDROID_HOME" $package
            if($LASTEXITCODE -or !(Test-Path "$env:ANDROID_HOME\$($package.Replace(';','\'))\source.properties")){throw "SDK package unavailable: $package"}
        }
    }
    $settings="$kit\godot\editor_data\editor_settings-4.8.tres"
    if(!(Test-Path $settings)){
        $j=$env:JAVA_HOME.Replace('\','/')
        $s=$env:ANDROID_HOME.Replace('\','/')
        Set-Content -Encoding ascii $settings @('[gd_resource type="EditorSettings" format=3]','','[resource]',"export/android/java_sdk_path = ""$j""","export/android/android_sdk_path = ""$s""")
    }
}
& $python --version
if((& $godot --version) -ne $pin.godot){throw 'Unexpected Godot version'}
if(!$SetupOnly){& $godot --editor --path client}
