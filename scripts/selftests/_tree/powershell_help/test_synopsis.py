#!/usr/bin/env python3
# SELF-TEST-POPULATION: tree — it lists every tracked .ps1 of the repository, wherever it sits, and reads each one that carries help
"""The help of every tracked PowerShell script is the script's own: `Get-Help <script>` shows the text of its `.SYNOPSIS`,
never the syntax line PowerShell generates from the parameters.

PowerShell reads no comment-based help from a `<# ... #>` block when another comment touches the line the block opens on
(a `#Requires` line, a `#!` line, a `#` line or a block comment on the line before it): the script then shows its
parameter names and nothing else, and nothing fails. A blank line between the two, or the block on the first line of the
file, keeps the help. A `.SYNOPSIS` in a script's text is taken to be the script's own.

The check asks PowerShell (`pwsh`) for the help of each script and compares the synopsis it shows with the text the
script's own help block gives its `.SYNOPSIS`. Three cases:
  - the reader of a script's own synopsis, on the shapes a help block takes (no PowerShell);
  - planted scripts: one whose help block a `#Requires` line touches, one a blank line separates from it, one that opens
    the file, one that carries a `.SYNOPSIS` in `#` lines, one with no help: the touched one and the `#` one are the only
    findings (one `pwsh` process);
  - every tracked `.ps1` of the repository that carries a `.SYNOPSIS` (one `pwsh` process)."""
import json
import re
import subprocess
import sys
from pathlib import Path

import lane_classification
import selftest_cases
from scratch_repo import scratch_dir
from standard_streams import ensure_utf8

REPO = selftest_cases.REPO

#: The keywords of comment-based help: a line that opens one ends the text of the keyword before it.
_KEYWORDS = ("SYNOPSIS", "DESCRIPTION", "PARAMETER", "EXAMPLE", "INPUTS", "OUTPUTS", "NOTES", "LINK", "COMPONENT", "ROLE",
             "FUNCTIONALITY", "FORWARDHELPTARGETNAME", "FORWARDHELPCATEGORY", "REMOTEHELPRUNSPACE", "EXTERNALHELP")
_KEYWORD_LINE = re.compile(rf"^[ \t]*\.(?:{'|'.join(_KEYWORDS)})\b", re.I | re.M)
_SYNOPSIS_LINE = re.compile(r"^[ \t]*\.SYNOPSIS[ \t]*$", re.I | re.M)
#: A `.SYNOPSIS` line anywhere in a script, in a block comment or after a `#`: the script carries help.
_CARRIES = re.compile(r"^[ \t]*#?[ \t]*\.SYNOPSIS[ \t]*$", re.I | re.M)
_BLOCK = re.compile(r"<#(.*?)#>", re.S)

#: What to do about a script that shows the generated line, said once in the report.
_FIX = ("PowerShell reads no help from a `<#` block when a comment sits on the line before it (a `#Requires` line is a "
        "comment): leave a blank line between them")

#: PowerShell's side: the script paths arrive as a JSON array on stdin, and each one's `Get-Help` synopsis leaves as one
#: JSON object keyed by the path, ASCII only, so no console encoding is in play.
_ASK = ("$ErrorActionPreference = 'Stop'; $shown = [ordered]@{}; "
        "foreach ($p in @([Console]::In.ReadToEnd() | ConvertFrom-Json)) { $shown[$p] = [string](Get-Help -Name $p -Full).Synopsis }; "
        "$shown | ConvertTo-Json -Compress -EscapeHandling EscapeNonAscii")


def _words(text: str) -> str:
    return " ".join(text.split())


def _own_synopsis(text: str) -> str | None:
    """The text a script's first `<# ... #>` block that holds a `.SYNOPSIS` line gives it (up to the next help keyword or
    the end of the block), whitespace collapsed; None when no block holds one."""
    for block in _BLOCK.finditer(text):
        body = block.group(1)
        if keyword := _SYNOPSIS_LINE.search(body):
            rest = body[keyword.end():]
            end = _KEYWORD_LINE.search(rest)
            return _words(rest[:end.start()] if end else rest)
    return None


def _tracked_scripts(root: Path) -> list[str]:
    return sorted(p for p in lane_classification.tracked(root) if p.endswith(".ps1") and (root / p).is_file())


def _carried(root: Path, rels: list[str]) -> dict[str, str | None]:
    """{path: its own synopsis} of each script of `rels` that carries a `.SYNOPSIS` line; None when no `<# ... #>` block
    of it holds one."""
    out: dict[str, str | None] = {}
    for rel in rels:
        text = (root / rel).read_text(encoding="utf-8-sig")
        if _CARRIES.search(text):
            out[rel] = _own_synopsis(text)
    return out


def _shown(paths: list[Path]) -> dict[str, str]:
    """The synopsis `Get-Help` shows for each script, by the script's path, from ONE `pwsh` process."""
    run = subprocess.run(["pwsh", "-NoProfile", "-NonInteractive", "-Command", _ASK], input=json.dumps([str(p) for p in paths]),
                         capture_output=True, text=True, encoding="utf-8")
    if run.returncode != 0:
        raise RuntimeError(f"pwsh exited {run.returncode} asking for the help of {len(paths)} script(s): {run.stderr.strip()}")
    return json.loads(run.stdout)


def _wrong(root: Path, scripts: dict[str, str | None]) -> dict[str, tuple[str | None, str | None]]:
    """{path: (the synopsis Get-Help shows, the script's own)} for each script of `scripts` whose help does not show its
    own synopsis; (None, None) for a script whose own synopsis this check cannot read."""
    out: dict[str, tuple[str | None, str | None]] = {rel: (None, None) for rel, own in scripts.items() if own is None}
    readable = {rel: own for rel, own in scripts.items() if own is not None}
    shown = _shown([root / rel for rel in readable]) if readable else {}
    for rel, own in readable.items():
        got = _words(shown[str(root / rel)])
        if got != own:
            out[rel] = (got, own)
    return out


def _report(wrong: dict[str, tuple[str | None, str | None]]) -> str:
    said = [f"{rel}: " + ("its `.SYNOPSIS` sits in no `<# ... #>` block, so this check cannot tell what the help should show"
                          if got is None else f"Get-Help shows {got[:90]!r}, not its own synopsis {(own or '')[:90]!r}")
            for rel, (got, own) in sorted(wrong.items())]
    return "; ".join(said) + f" ({_FIX})"


def case_00_a_scripts_own_synopsis_is_the_text_of_its_keyword(expect):
    expect.equal("lines up to the next keyword, whitespace collapsed",
                 _own_synopsis("<#\n.SYNOPSIS\n  One\n  two.\n\n.DESCRIPTION\nOther.\n#>\n"), "One two.")
    expect.equal("a synopsis that ends the block", _own_synopsis("<#\n.SYNOPSIS\nLast.\n#>\nparam()\n"), "Last.")
    expect.equal("the first block that holds a .SYNOPSIS is the help",
                 _own_synopsis("<# a plain comment #>\n<#\n.SYNOPSIS\nSecond.\n.PARAMETER A\nthe A.\n#>\n"), "Second.")
    expect.equal("a block with no .SYNOPSIS gives none", _own_synopsis("<#\n.DESCRIPTION\nOnly.\n#>\n"), None)
    expect.equal("a keyword is read in any case", _own_synopsis("<#\n.synopsis\nLower.\n#>\n"), "Lower.")


def case_01_a_comment_touching_the_help_block_is_the_finding(expect):
    root = scratch_dir("script-help-")
    planted = {
        "touched.ps1": "#Requires -Version 7.0\n<#\n.SYNOPSIS\nTouched.\n#>\nparam([string]$A)\n",
        "apart.ps1": "#Requires -Version 7.0\n\n<#\n.SYNOPSIS\nApart.\n#>\nparam([string]$A)\n",
        "first.ps1": "<#\n.SYNOPSIS\nFirst.\n#>\nparam([string]$A)\n",
        "lines.ps1": "# .SYNOPSIS\n# Written in lines.\nparam([string]$A)\n",
        "plain.ps1": "# A script that carries no help.\nparam([string]$A)\n",
    }
    for name, text in planted.items():
        (root / name).write_text(text, encoding="utf-8", newline="\n")
    scripts = _carried(root, sorted(planted))
    expect.equal("a script with no .SYNOPSIS carries none; a `#` one carries one no block holds",
                 scripts, {"apart.ps1": "Apart.", "first.ps1": "First.", "lines.ps1": None, "touched.ps1": "Touched."})
    wrong = _wrong(root, scripts)
    expect.equal("the script a #Requires line touches and the one written in # lines are the findings, never the others",
                 sorted(wrong), ["lines.ps1", "touched.ps1"])
    shown_for_touched = wrong.get("touched.ps1", ("", ""))[0] or ""
    expect("the touched script's help shows the line PowerShell generates from its parameters",
           "touched.ps1 [[-A] <string>]" in shown_for_touched, _report(wrong))


def case_02_every_tracked_script_that_carries_a_synopsis_shows_its_own(expect):
    scripts = _carried(REPO, _tracked_scripts(REPO))
    expect("the net holds scripts: a check over none is no check", scripts, "no tracked .ps1 carries a .SYNOPSIS")
    wrong = _wrong(REPO, scripts)
    expect(f"each of the {len(scripts)} tracked scripts that carry a .SYNOPSIS shows its own in Get-Help", not wrong,
           _report(wrong))


if __name__ == "__main__":
    ensure_utf8()
    sys.exit(selftest_cases.run(sys.modules[__name__]))
