$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$dist = $repo
New-Item -ItemType Directory -Force $dist | Out-Null
$zipPath = Join-Path $dist '2412456_尚文轩_实验二.zip'
$relative = @('README.md','DESIGN.md','CMakeLists.txt','build.ps1','build-msvc.cmd','bootstrap-sdk.ps1')
$relative += Get-ChildItem "$PSScriptRoot/src" -File | ForEach-Object { "src/$($_.Name)" }
$relative += @('bin/packet_capture.exe','bin/parser_tests.exe')
$relative += Get-ChildItem "$PSScriptRoot/tests" -File |
    Where-Object { $_.Name -notin @('prepare_report.py','render_preview.py') } |
    ForEach-Object { "tests/$($_.Name)" }
$relative += Get-ChildItem "$PSScriptRoot/evidence" -File | ForEach-Object { "evidence/$($_.Name)" }
Add-Type -AssemblyName System.IO.Compression
$stream = [IO.File]::Open($zipPath,[IO.FileMode]::Create)
$archive = [IO.Compression.ZipArchive]::new($stream,[IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($item in $relative) {
        $source = Join-Path $PSScriptRoot $item
        if (!(Test-Path -LiteralPath $source -PathType Leaf)) { throw "Missing deliverable: $source" }
        $entry = $archive.CreateEntry($item)
        $input = [IO.File]::OpenRead($source); $output = $entry.Open()
        try { $input.CopyTo($output) } finally { $output.Dispose(); $input.Dispose() }
    }
} finally { $archive.Dispose(); $stream.Dispose() }
Get-FileHash -Algorithm SHA256 $zipPath | Format-List
Write-Host "Submission archive: $zipPath"

Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'report/main.pdf') -Destination (Join-Path $repo '2412456_尚文轩_实验二_实验报告.pdf') -Force
