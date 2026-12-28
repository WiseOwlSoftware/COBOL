# Wise Owl COBOL — Claude Code Instructions

## The goal
A production-quality, commercial COBOL compiler that can be supported for decades. Wise Owl COBOL (repo
`WiseOwlSoftware/COBOL`; code `src/WiseOwl.Cobol.*`, solution `WiseOwl.Cobol.sln`, exe `cobol`, NuGet `WiseOwl.COBOL`)
compiles COBOL into idiomatic typed-native C# built by Roslyn: a COBOL record is a .NET `record struct`, an elementary
item a native field. Target: ISO/IEC 1989:2023 conformance, with correct 1985, 2002 and 2014 support.

**Progress is measured in compiler terms only:** wrong answers fixed, legal source accepted, illegal source diagnosed
correctly, GAP rows closed per edition. Process, tooling and test infrastructure are worth doing only when they unblock
named compiler work; if a week's commits are mostly process, stop and cut.

## Ownership
The codebase is Claude's to run (design, scope, structure, what to build next, whether to use subagents). Decide,
write a short `kind: decision` note in `kb/Work/` when the reasoning is worth keeping, and proceed. Wasted money,
tokens or owner time is a defect of the session that spent it.
**The owner's, asked one bare question at a time:** money and quota beyond the plan in force, accounts and credentials,
anything sent to people outside (ANSI, upstream reports, email), publishing or licensing, and deleting history or
branches others use. A Mythos or Fable dispatch needs the owner's approval for that dispatch.

## How to build it
1. **The ISO spec (`specs/ISO_COBOL_2023.md`; 1985 in `specs/ANSI_COBOL_1985.md`) defines correct behavior.** Derive
   the expected result from the clause before reading code, and cite it (`§2023:8.4.2.3.4 GR1b`; check with
   `python scripts/spec/cite.py --check`). NIST and the GnuCOBOL differential are regression nets, not authority:
   another compiler agreeing with ours is no evidence of conformance, and a difference sends us back to the clause.
   Where the standard leaves something to the implementor, choose a reasonable definition: weigh users' expectations,
   existing programs of GnuCOBOL, IBM and Micro Focus, the fit with .NET and our design, and consistency with our other
   choices. Consider aligning with GnuCOBOL; it is no absolute rule. Record choice and reason in `docs/conformance/`.
2. **Fix the root cause**, completely, and look for its siblings. No workarounds, and never change valid COBOL to avoid
   a compiler bug. There is no backward compatibility to keep: a rename changes every caller.
3. **Prefer the design that stays supportable**, and re-design when the work shows it is needed. Minimize special cases: when one
   rule or implementation covers every path, use it, not a flag, branch or method for one path. The architectural
   commitments are in `PROMPT.md`; the subsystem designs in `docs/DESIGN.md` and `docs/rearchitecture/DESIGN-*.md`.
   Keep a design doc true when you change what it describes.
4. **Tests prove behavior.** A fix carries a test of what the compiled program does or what the compiler diagnoses,
   with the expected value taken from the spec. Do not add tests that grep source code to freeze a code shape.
5. **Say what is true.** Report done, passing or fixed only with the evidence in hand (the command and its verdict,
   the merged pull request).

## The register
`kb/Work/` holds one note per open defect or decision; `python scripts/spec/work.py next` ranks what to fix by what it
does to a user's program. A fix flips its note's `status` in the same change.

## Tooling
The gate and agent tooling that exist today (`scripts/build-local.ps1`, the skills, the agents) are means, not rules.
Use them, change them or replace them as the goal requires.

**Land in rounds (owner's rule): get code to main; fix all the bugs found at once; get the fixes to main; repeat.**
- Green work lands now. It never waits for another branch, for a repair of something else, or for the next review; a
  defect found in it afterwards goes into the next round. A known regression stays out until it is fixed.
- A round is every open fix, worked in parallel: agents commit on sub-branches with targeted checks only, the lead merges
  what is ready into ONE round branch, and it lands as one pull request. What is not ready joins the next round. Never a
  branch or pull request per small fix. Other kinds of work (tooling, a docs set, an edition's suite) keep a branch of
  their own, one per conceptual chunk and never mixed, and land the same way.
- **Local checks verify the change; CI verifies everything else.** Queue the pull request as soon as the merged tree builds,
  the change's own and related tests pass, and the static checks pass (the `gate` skill). Do not run the whole test
  population locally: the merge group does, on the merged tree and on every back end. A red merge group is fixed in the round.
- Each round ends with a line in the landing log (the `gate` skill), and every fifth round the lead asks whether this is
  still the most productive way to land, and changes it if the log says so.

Landing is a pull request set to auto-merge
(`gh pr create`, then `gh pr merge <n> --auto`): GitHub's merge queue runs CI (`ci-gate`) on the merged tree and
main moves only when it is green.

## Where things live
`docs/DOC_INDEX.md` maps the docs. Specs: `specs/`; the licensed PDFs are the private submodule `specs-private`
(`scripts/render-spec-page.py <page>` renders a page when a syntax diagram matters). Implementor environment variables
are `WISEOWL_COBOL_*`. Live state: `python scripts/session_probe.py`.
