$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$dist = $repo
New-Item -ItemType Directory -Force $dist | Out-Null
$zipPath = Join-Path $dist '2412456_尚文轩_实验三.zip'
$relative = @('README.md','PROTOCOL.md','CMakeLists.txt','build.ps1','build-msvc.cmd')
foreach ($directory in @('src','tests','samples','evidence')) {
    $relative += Get-ChildItem (Join-Path $PSScriptRoot $directory) -Recurse -File |
        Where-Object { $_.FullName -notmatch '[\\/]__pycache__[\\/]' -and $_.Name -notin @('prepare_report.py','render_preview.py') } |
        ForEach-Object { $_.FullName.Substring($PSScriptRoot.Length+1).Replace('\','/') }
}
$relative += @('bin/rudp.exe','bin/protocol_tests.exe')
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

Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'report/main.pdf') -Destination (Join-Path $repo '2412456_尚文轩_实验三_实验报告.pdf') -Force
