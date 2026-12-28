# Contributing to Wise Owl COBOL

Thank you for your interest in Wise Owl COBOL — a COBOL compiler that implements ISO/IEC 1989:2023, with
correct support for the 1985, 2002 and 2014 editions, and compiles COBOL to idiomatic typed-native C# built by
Roslyn.

This guide covers how to report a problem and how to propose a change. By participating you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Ways to contribute

- **Report a wrong answer.** A program that compiles and runs but produces output the standard does not allow is the
  most valuable report you can file. Use the *Wrong output* issue form.
- **Report a compiler crash.** Any unhandled exception, stack trace or hang in the `cobol` command is a bug, whatever
  the input. Use the *Compiler crash* form.
- **Report a conformance finding.** The compiler rejects source the standard allows, accepts source it forbids, or
  gates a construct to the wrong edition. Use the *Conformance finding* form and cite the clause.
- **Improve the documentation**, including the conformance statement (`docs/conformance/`), the implementor-defined
  determinations.
- **Send a pull request** — see below.

Security vulnerabilities are **not** filed as issues; see [SECURITY.md](SECURITY.md).

## The standard is the authority

Every question of syntax, semantics or output is settled by the text of **ISO/IEC 1989:2023**. The Markdown
transcription lives at `specs/ISO_COBOL_2023.md`. When you report a defect or change behavior, cite the exact clause,
syntax rule (SR) or general rule (GR), and name the edition of the standard you cite. The format is
`§<edition>:<locator>[ <rule>]`: for example `§2023:14.9.25.3 SR1`, or `§1985:VI.5.3.4 GR3` for ANSI X3.23-1985, whose
locator is the Roman section and then that section's own paragraph number. `scripts/spec/citation.py` documents the
format and parses it. Check the citation mechanically:

```bash
python scripts/spec/cite.py --check "§2023:14.9.25.3 SR1" "<the text you are quoting>"
```

Other compilers (GnuCOBOL, IBM Enterprise COBOL, Micro Focus) and the NIST CCVS suite are useful evidence, but they
are not authority. Where the standard leaves a choice to the implementor, Wise Owl COBOL chooses a reasonable
definition. The choice weighs what users expect, what existing programs of GnuCOBOL, IBM Enterprise COBOL and Micro
Focus rely on, the fit with .NET and with this compiler's design, and consistency with its other choices. Aligning
with GnuCOBOL is considered each time and is often the best choice, but it is no fixed rule. The choice and its reason
are recorded in the conformance statement (`docs/conformance/`).

## Contributor License Agreement

Wise Owl COBOL is distributed under the [Business Source License 1.1](LICENSE), and the licensor also offers commercial
licenses. So that every contribution can be distributed under all of those terms, **each contributor signs the
[Contributor License Agreement](CLA.md) once**, before their first pull request can be merged. You keep the
copyright in your contribution; the agreement grants the project the licenses it needs to ship it.

A bot comments on your first pull request with a link to sign. It takes a minute, and it covers every future pull
request you make.

## Building and testing

Prerequisites: the **.NET 11 SDK**, **PowerShell 7+** (`pwsh`, used for ANTLR parser generation and the gate
scripts), **Python 3.14+** and **Java 21+** (for ANTLR).

```bash
git clone https://github.com/WiseOwlSoftware/COBOL.git
cd COBOL
dotnet build WiseOwl.Cobol.sln
```

Always build the **solution**, not a single project, before running tests with `--no-build`; otherwise you test a
stale compiler.

**Line endings are LF, everywhere.** `.gitattributes` (`* text=auto eol=lf`) checks every text file out LF on
Windows too, whatever your `core.autocrlf`, and `python scripts/line_endings.py --check` refuses a CR in any tracked
text file and any file whose `.gitattributes` say anything but `-text` or text with `eol=lf`. Once per clone, let a
merge or rebase compare branches after that normalization, so a branch cut before it never conflicts on line endings
alone:

```bash
git config merge.renormalize true
```

A checkout made before the rule is still CRLF on disk: `python scripts/line_endings.py --fix` rewrites it once and
re-states the index entries the rewrite made stale, so `git status` reads the tree clean afterwards.

`scripts/build-local.ps1` (or `bash scripts/build-local.sh`) builds the solution, runs the Unit and Conformance tests,
the doc audits and the work-register check; its last line, `=== BUILD-LOCAL: `, reads `GREEN` when every step passed. CI runs Windows and Linux for every pull request, and `main` merges only on a passing
`ci-gate` check.

## Questions

Start from the documentation map in `docs/DOC_INDEX.md`.
