$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$target = Join-Path (Split-Path $PSScriptRoot -Parent) 'techshop_app'
if (Test-Path $target) { throw "Target already exists: $target. Rename it or choose a new folder manually." }
function Check-Exit { if ($LASTEXITCODE -ne 0) { throw "Command failed: exit $LASTEXITCODE" } }
flutter create --platforms=android --org kz.edu --project-name techshop $target
Check-Exit
Copy-Item -Path (Join-Path $PSScriptRoot 'pubspec.yaml') -Destination $target -Force
Remove-Item (Join-Path $target 'lib') -Recurse -Force
Remove-Item (Join-Path $target 'test') -Recurse -Force
Copy-Item (Join-Path $PSScriptRoot 'lib') -Destination $target -Recurse
Copy-Item (Join-Path $PSScriptRoot 'test') -Destination $target -Recurse
Copy-Item (Join-Path $PSScriptRoot 'docs') -Destination $target -Recurse
Copy-Item (Join-Path $PSScriptRoot 'README.md') -Destination $target -Force
Copy-Item (Join-Path $PSScriptRoot 'firestore.rules') -Destination $target -Force
$manifest = Join-Path $target 'android/app/src/main/AndroidManifest.xml'
$xml = Get-Content -Raw $manifest
if ($xml -notmatch 'android.permission.INTERNET') {
  $xml = $xml -replace '(?s)(<manifest[^>]*>)', ('$1' + "`r`n    <uses-permission android:name=""android.permission.INTERNET"" />")
  [System.IO.File]::WriteAllText($manifest, $xml, [System.Text.UTF8Encoding]::new($false))
}
Set-Location $target
flutter pub get
Check-Exit
dart run build_runner build --delete-conflicting-outputs
Check-Exit
Write-Host "Project ready: $target. Run flutter analyze, flutter test, then flutter run."
