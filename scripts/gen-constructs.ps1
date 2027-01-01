# Copyright (c) 2026 Brent Rector.
# Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
#
# gen-constructs.ps1 — generate the construct registry from THE canonical catalogue
# (rearchitecture PHASE 02, P2.5). tests/version-matrix/constructs/ (one JSON file per construct, kb/Work PB5110) is the SINGLE hand-authored source;
# this script renders it into two committed C# build-outputs, mirroring the gen-reserved-words.ps1 discipline
# (manual regen + committed .g.cs + a drift test — ConstructRegistryDriftTests — asserts they agree; there is no
# MSBuild build hook, so a stale .g.cs is caught by CI, not a silent wrong build).
#
# Input:
#   tests/version-matrix/constructs/<id>.json — the canonical rows: id / display / introducedIn / removedIn / obsoleteIn / archaicIn /
#                                           diagnosticCode / citation / citation2002 / citation2014 / rule1985 / rule2002 / rule2014 / withoutEffect / directiveWords (+ description / vcr / source /
#                                           status / expectDiagnostic / requires used by the version-matrix tests, not the
#                                           registry). directiveWords lists the ISO §2023:7.3 compiler-
#                                           directive words the row gates; CompilerDirectiveCatalog inverts them into
#                                           the word → row map the text-manipulation stage gates on, so a new
#                                           directive is ONE row here plus a regen — never a hand-kept name set.
# Outputs (ALL committed; ConstructRegistryDriftTests asserts they equal the construct catalogue):
#   src/WiseOwl.Cobol.Editions/ConstructRegistry.g.cs  — the ConstructRegistry.Entries list (a partial).
#   src/WiseOwl.Cobol.Editions/Constructs.g.cs         — one `public const string <PascalId> = "<id>";` per row.

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'LfText.psm1') -Force   # every tracked output is written LF (kb/Work PB3029)
$repo = Split-Path -Parent $PSScriptRoot
$jsonDir  = Join-Path $repo 'tests/version-matrix/constructs'
$regOut   = Join-Path $repo 'src/WiseOwl.Cobol.Editions/ConstructRegistry.g.cs'
$idsOut   = Join-Path $repo 'src/WiseOwl.Cobol.Editions/Constructs.g.cs'

function To-Pascal([string]$id) {
    (($id -split '-') | ForEach-Object {
        if ($_.Length -eq 0) { '' } else { $_.Substring(0,1).ToUpper() + $_.Substring(1) }
    }) -join ''
}
function Esc([string]$s) { $s.Replace('\','\\').Replace('"','\"') }
function NullOrInt($v) { if ($null -eq $v) { 'null' } else { [string][int]$v } }

# One file per construct, read in ordinal file-name order (the order every reader agrees on, scripts/spec/construct_store.py).
$files = [string[]]@(Get-ChildItem -LiteralPath $jsonDir -Filter '*.json' | ForEach-Object { $_.Name })
[array]::Sort($files, [System.StringComparer]::Ordinal)
$rows = @($files | ForEach-Object { Get-Content -Raw -LiteralPath (Join-Path $jsonDir $_) | ConvertFrom-Json })
if ($rows.Count -lt 1) { throw "tests/version-matrix/constructs/ holds 0 rows" }
foreach ($i in 0..($rows.Count - 1)) {
    if ($files[$i] -ne "$($rows[$i].id).json") { throw "constructs/$($files[$i]): the file name is not its row's id '$($rows[$i].id)'" }
}

# --- validate: unique ids, unique PascalIds, required fields present ---
$seenId = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
$seenPascal = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::Ordinal)
foreach ($r in $rows) {
    foreach ($f in 'id','display','diagnosticCode','citation','introducedIn') {
        if ($null -eq $r.$f) { throw "row '$($r.id)' is missing required field '$f'" }
    }
    if (-not $seenId.Add($r.id)) { throw "duplicate construct id '$($r.id)'" }
    if (-not $seenPascal.Add((To-Pascal $r.id))) { throw "PascalId collision for '$($r.id)'" }
    # ⛔ THE ARCHAIC EDGE (archaicIn): the first edition whose archaic list names the construct (§2002:G.1, §2014:F.1, §2023:F.1).
    # COBOL-85 has no archaic category, and an element that moves to the obsolete list moves there LATER (archaic first).
    if ($null -ne $r.archaicIn) {
        if ([int]$r.archaicIn -lt 2002) { throw "row '$($r.id)': archaicIn $($r.archaicIn) — COBOL-85 lists no archaic elements" }
        if ($null -ne $r.obsoleteIn -and [int]$r.obsoleteIn -le [int]$r.archaicIn) { throw "row '$($r.id)': obsoleteIn $($r.obsoleteIn) is not after archaicIn $($r.archaicIn)" }
        if ($null -ne $r.removedIn -and [int]$r.removedIn -le [int]$r.archaicIn) { throw "row '$($r.id)': removedIn $($r.removedIn) is not after archaicIn $($r.archaicIn)" }
    }
    if ($null -ne $r.withoutEffect -and $null -eq $r.removedIn) { throw "row '$($r.id)': withoutEffect on a construct no edition removed" }
    # ⛔ A DIRECTIVE ROW CARRIES ITS OPERAND SYNTAX. "Which words may follow the directive word"
    # is the same kind of fact as "from which edition may the word appear", so it lives on the same row — and the
    # partition is TOTAL by construction: words (a closed set, checked centrally), text (content unchecked, and
    # the citation says by whose decision), or stage (a named downstream stage parses it). The state this check
    # forbids is the one that shipped: a directive nobody checked and nothing recorded as unchecked.
    if ($null -ne $r.directiveWords -and @($r.directiveWords).Count -gt 0) {
        if ($null -eq $r.directiveOperand) { throw "directive row '$($r.id)' has directiveWords but no directiveOperand — see DirectiveOperandSyntax (kb/Work PB794)" }
        if ($r.directiveOperand.form -notin 'words','text','stage') { throw "row '$($r.id)': directiveOperand.form '$($r.directiveOperand.form)' is not words/text/stage" }
        if ([string]::IsNullOrWhiteSpace($r.directiveOperand.citation)) { throw "row '$($r.id)': directiveOperand needs a citation — an unchecked operand is a cited decision, never a silence" }
        if ($r.directiveOperand.form -eq 'stage' -and [string]::IsNullOrWhiteSpace($r.directiveOperand.owner)) { throw "row '$($r.id)': a stage-owned operand needs an owner" }
        if ($r.directiveOperand.form -eq 'words' -and @($r.directiveOperand.choice).Count -eq 0 -and -not $r.directiveOperand.directiveName) { throw "row '$($r.id)': a words operand needs a choice or a directiveName alternative" }
        # An implementor-defined NAME position (§2023:7.3.9.2's call-convention-name-1) is not a column: its admissible
        # words are the names the implementor DEFINES, which belong in the row's choice (a column
        # admitting "any COBOL word" would accept names that select nothing).
        if ($null -ne $r.directiveOperand.userWord) { throw "row '$($r.id)': directiveOperand.userWord is not a column — list the implementor-defined names in choice (kb/Work PB1383)" }
    }
    elseif ($null -ne $r.directiveOperand) { throw "row '$($r.id)' carries directiveOperand but no directiveWords" }
    # A directive's PLACEMENT rule — where §2023:7.3 says it may not be written — is data on
    # the same row, so the stage that judges the rule shape is written once and a new directive with the same
    # restriction is one field here.
    if ($null -ne $r.directivePlacement) {
        if ($null -eq $r.directiveWords -or @($r.directiveWords).Count -eq 0) { throw "row '$($r.id)' carries directivePlacement but no directiveWords" }
        if ($r.directivePlacement.rule -notin 'outsideCompilationUnits','beforeFirstCompilationUnit','betweenClauses') { throw "row '$($r.id)': directivePlacement.rule '$($r.directivePlacement.rule)' is not outsideCompilationUnits/beforeFirstCompilationUnit/betweenClauses" }
        if ([string]::IsNullOrWhiteSpace($r.directivePlacement.citation) -or [string]::IsNullOrWhiteSpace($r.directivePlacement.text)) { throw "row '$($r.id)': directivePlacement needs a citation and the rule's text" }
    }
}

$hdr = @"
// <auto-generated>
// Generated by scripts/gen-constructs.ps1 from tests/version-matrix/constructs/ — DO NOT EDIT; re-run the script.
// tests/version-matrix/constructs/ is THE canonical version-matrix catalogue; ConstructRegistryDriftTests
// asserts this output equals it (a stale file is a CI failure, not a silent wrong build).
// </auto-generated>
"@

# ---- 1. ConstructRegistry.g.cs (the Entries partial) ----
$sb = [System.Text.StringBuilder]::new()
[void]$sb.AppendLine($hdr)
[void]$sb.AppendLine('namespace WiseOwl.Cobol.Editions;')
[void]$sb.AppendLine('')
[void]$sb.AppendLine('public static partial class ConstructRegistry')
[void]$sb.AppendLine('{')
[void]$sb.AppendLine('    /// <summary>The in-code rendering of the construct catalogue (generated). Pending rows (not yet')
[void]$sb.AppendLine('    /// implemented) are REGISTERED — their edition metadata is frozen here.</summary>')
[void]$sb.AppendLine('    public static readonly IReadOnlyList<ConstructDialectStatus> Entries =')
[void]$sb.AppendLine('    [')
foreach ($r in $rows) {
    $line = '        new("{0}", "{1}", {2}, {3}, {4}, "{5}", "{6}")' -f `
        (Esc $r.id), (Esc $r.display), ([int]$r.introducedIn), (NullOrInt $r.removedIn), (NullOrInt $r.obsoleteIn), `
        (Esc $r.diagnosticCode), (Esc $r.citation)
    # The object initializer carries only the fields a row has, so the 200-odd plain rows keep their one-line rendering.
    $inits = [System.Collections.Generic.List[string]]::new()
    # The rule a relaxation row's program breaks at each edition below it: the edition gate cites it at that --std.
    if (-not [string]::IsNullOrEmpty($r.rule1985)) { $inits.Add('Rule1985 = "{0}"' -f (Esc $r.rule1985)) }
    if (-not [string]::IsNullOrEmpty($r.rule2002)) { $inits.Add('Rule2002 = "{0}"' -f (Esc $r.rule2002)) }
    if (-not [string]::IsNullOrEmpty($r.rule2014)) { $inits.Add('Rule2014 = "{0}"' -f (Esc $r.rule2014)) }
    # The row's citation as COBOL-2002 and COBOL-2014 read it, for a flagged element whose citation names a later rule.
    if (-not [string]::IsNullOrEmpty($r.citation2002)) { $inits.Add('Citation2002 = "{0}"' -f (Esc $r.citation2002)) }
    if (-not [string]::IsNullOrEmpty($r.citation2014)) { $inits.Add('Citation2014 = "{0}"' -f (Esc $r.citation2014)) }
    # The first edition whose archaic list names the construct: the gate words its COBOL0903 "archaic" from there.
    if ($null -ne $r.archaicIn) { $inits.Add('ArchaicIn = {0}' -f ([int]$r.archaicIn)) }
    # What a removed construct without effect on the program is to the compiled program: every compilation but a strict one accepts it.
    if (-not [string]::IsNullOrEmpty($r.withoutEffect)) { $inits.Add('WithoutEffect = "{0}"' -f (Esc $r.withoutEffect)) }
    # The ISO §2023:7.3 directive words this row gates.
    if ($null -ne $r.directiveWords -and @($r.directiveWords).Count -gt 0) {
        $words = (@($r.directiveWords) | ForEach-Object { '"' + (Esc $_) + '"' }) -join ', '
        $init = 'DirectiveWords = [{0}]' -f $words
        # The OPERAND column — which words may FOLLOW the directive word, on the same row that
        # already says from which edition the word may appear at all. Every directive row carries one (the
        # validation above refuses a row that does not), so a new directive cannot be silently unchecked.
        $init += ', DirectiveOperand = new() { Form = DirectiveOperandForm.' + (To-Pascal $r.directiveOperand.form)
        if ($null -ne $r.directiveOperand.optionalWords -and @($r.directiveOperand.optionalWords).Count -gt 0) {
            $init += ', OptionalWords = [{0}]' -f ((@($r.directiveOperand.optionalWords) | ForEach-Object { '"' + (Esc $_) + '"' }) -join ', ')
        }
        if ($null -ne $r.directiveOperand.choice -and @($r.directiveOperand.choice).Count -gt 0) {
            $init += ', Choice = [{0}]' -f ((@($r.directiveOperand.choice) | ForEach-Object { '"' + (Esc $_) + '"' }) -join ', ')
        }
        if ($r.directiveOperand.choiceOmissible) { $init += ', ChoiceOmissible = true' }
        if ($r.directiveOperand.directiveName)   { $init += ', DirectiveName = true' }
        if ($null -ne $r.directiveOperand.excludedDirectives -and @($r.directiveOperand.excludedDirectives).Count -gt 0) {
            $init += ', ExcludedDirectives = [{0}]' -f ((@($r.directiveOperand.excludedDirectives) | ForEach-Object { '"' + (Esc $_) + '"' }) -join ', ')
        }
        if ($null -ne $r.directiveOperand.noOperandWords -and @($r.directiveOperand.noOperandWords).Count -gt 0) {
            $init += ', NoOperandWords = [{0}]' -f ((@($r.directiveOperand.noOperandWords) | ForEach-Object { '"' + (Esc $_) + '"' }) -join ', ')
        }
        if ($r.directiveOperand.operandRequired) { $init += ', OperandRequired = true' }
        if (-not [string]::IsNullOrEmpty($r.directiveOperand.owner)) { $init += ', Owner = "{0}"' -f (Esc $r.directiveOperand.owner) }
        if (-not [string]::IsNullOrEmpty($r.directiveOperand.citation2002)) { $init += ', Citation2002 = "{0}"' -f (Esc $r.directiveOperand.citation2002) }
        $init += ', Citation = "{0}" }}' -f (Esc $r.directiveOperand.citation)
        if ($null -ne $r.directivePlacement) {
            $rule = $r.directivePlacement.rule
            $init += ', Placement = new(DirectivePlacementRule.{0}, "{1}", "{2}"' -f ($rule.Substring(0,1).ToUpper() + $rule.Substring(1)), (Esc $r.directivePlacement.citation), (Esc $r.directivePlacement.text)
            if (-not [string]::IsNullOrEmpty($r.directivePlacement.citation2014)) { $init += ', Citation2014: "{0}"' -f (Esc $r.directivePlacement.citation2014) }
            $init += ')'
        }
        $inits.Add($init)
    }
    if ($inits.Count -gt 0) { $line += (' {{ {0} }}' -f ($inits -join ', ')) }
    [void]$sb.AppendLine($line + ',')
}
[void]$sb.AppendLine('    ];')
[void]$sb.AppendLine('}')
Set-LfContent -LiteralPath $regOut -Value $sb.ToString().TrimEnd()

# ---- 2. Constants.g.cs (compile-checked ids) ----
$sb = [System.Text.StringBuilder]::new()
[void]$sb.AppendLine($hdr)
[void]$sb.AppendLine('namespace WiseOwl.Cobol.Editions;')
[void]$sb.AppendLine('')
[void]$sb.AppendLine('/// <summary>Compile-checked construct row ids (P2.6): use <c>Constructs.X</c> at every')
[void]$sb.AppendLine('/// <see cref="ConstructRegistry.Check"/> call site so an unregistered id is a COMPILE error.</summary>')
[void]$sb.AppendLine('public static class Constructs')
[void]$sb.AppendLine('{')
foreach ($r in $rows) {
    [void]$sb.AppendLine(('    public const string {0} = "{1}";' -f (To-Pascal $r.id), (Esc $r.id)))
}
[void]$sb.AppendLine('}')
Set-LfContent -LiteralPath $idsOut -Value $sb.ToString().TrimEnd()

# (The former section 3 — Gating/GateId.cs — was DELETED at Exec Step E: the P2.7 forward-stamping
# consumer was abandoned (DEVLOG 679) and the enum had ZERO production consumers; the registry rows +
# Constructs consts are the live outputs.)

Write-Host ("gen-constructs: {0} rows -> Entries; {0} ids" -f $rows.Count)
