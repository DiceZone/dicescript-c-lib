param(
    [Parameter(Mandatory = $true)]
    [string]$Packcc
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$parsers = @(
    @{ Grammar = 'src/dicescript_parser.peg'; Output = 'src/dicescript_parser' },
    @{ Grammar = 'src/dicescript_vm_parser.peg'; Output = 'src/dicescript_vm_parser' }
)

if (-not (Test-Path -LiteralPath $Packcc -PathType Leaf)) {
    throw "PackCC executable not found: $Packcc"
}

foreach ($parser in $parsers) {
    $grammar = Join-Path $projectRoot $parser.Grammar
    $output = Join-Path $projectRoot $parser.Output
    & $Packcc -o $output $grammar
    if ($LASTEXITCODE -ne 0) {
        throw "PackCC failed for $($parser.Grammar) with exit code $LASTEXITCODE"
    }
    # Actions of a long left-recursive chain (1+1+1...) nest once per operator, so
    # the generated walker checks the stack like the rest of the library.
    $source = [System.IO.File]::ReadAllText("$output.c")
    $entry = "(static void pcc_do_action\([^)]*\) \{\r?\n    size_t i;\r?\n)"
    $guarded = $source -replace $entry, "`$1    if (DS_TOO_DEEP(ctx->auxil)) return;`n"
    if ($guarded -eq $source) { throw "pcc_do_action not found in $($parser.Output).c" }
    [System.IO.File]::WriteAllText("$output.c", $guarded)
    Write-Host "Regenerated $($parser.Output).c and $($parser.Output).h"
}
