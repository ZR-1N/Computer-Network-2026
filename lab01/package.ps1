$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$base = '2412456_尚文轩_实验一'
Add-Type -AssemblyName System.IO.Compression
function Write-SubmissionZip([string]$Path, [string[]]$Files) {
    $stream = [IO.File]::Open($Path,[IO.FileMode]::Create)
    $archive = [IO.Compression.ZipArchive]::new($stream,[IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($item in $Files) {
            $source = Join-Path $PSScriptRoot $item
            $entry = $archive.CreateEntry($item)
            $input = [IO.File]::OpenRead($source); $output = $entry.Open()
            try { $input.CopyTo($output) } finally { $output.Dispose(); $input.Dispose() }
        }
    } finally { $archive.Dispose(); $stream.Dispose() }
}
$sourceFiles = @(Get-ChildItem -LiteralPath $PSScriptRoot -File | ForEach-Object { $_.Name })
foreach ($directory in Get-ChildItem -LiteralPath $PSScriptRoot -Directory) {
    if ($directory.Name -eq 'report') { continue }
    $sourceFiles += Get-ChildItem -LiteralPath $directory.FullName -Recurse -File | ForEach-Object {
        $_.FullName.Substring($PSScriptRoot.Length + 1).Replace('\','/')
    }
}
Write-SubmissionZip (Join-Path $repo ($base + '.zip')) $sourceFiles
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'report/main.pdf') -Destination (Join-Path $repo ($base + '_实验报告.pdf')) -Force
