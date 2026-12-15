param([string]$Rom)
$ErrorActionPreference='Stop'
. "$PSScriptRoot\portable.ps1" -SetupOnly
if(!$Rom){
    $matchesHG=@(Get-ChildItem -LiteralPath 'private\roms' -File -Filter '*.nds' | Where-Object {
        $_.Length -eq 134217728 -and $_.Attributes -notmatch 'ReparsePoint' -and
        (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash -eq '65f02a56842b75aa92d775d56d657a56fe3fa993550b04dc20704ab82d760105'
    })
    if(!$matchesHG.Count){throw 'No matching US edition in private/roms. Originals are unchanged.'}
    $Rom=$matchesHG[0].FullName
}
$source=(Resolve-Path -LiteralPath $Rom).Path
& $godot --headless --path client --script res://tests/import_field.gd -- $source
if($LASTEXITCODE){throw 'Field import failed. Check ROM edition and disk space.'}
