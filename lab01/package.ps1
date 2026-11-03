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
$sourceFiles = @('README.md','CMakeLists.txt','build.ps1','build-msvc.cmd',
    'src/common.hpp','src/server.cpp','src/client.cpp')
Write-SubmissionZip (Join-Path $repo ($base + '_源码.zip')) $sourceFiles
Write-SubmissionZip (Join-Path $repo ($base + '_可执行程序.zip')) @('bin/chat_server.exe','bin/chat_client.exe')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'report/main.pdf') -Destination (Join-Path $repo ($base + '_实验报告.pdf')) -Force
