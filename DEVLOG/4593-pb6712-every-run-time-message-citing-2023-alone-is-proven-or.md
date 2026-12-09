## Entry 4593 — 2026-12-09 15:16 PST — PB6712: every run-time message citing §2023 alone is proven or read, and the three a COBOL-85 run reaches cite 1985

PB6712's open half was 280 runtime source lines that build a message citing §2023 alone, counted per file by a text scan that
could not tell a message a COBOL-85 run prints from one it never reaches. Wave 20262381 had classified them by a five-line
heuristic (87 checking-gated, 33 invariants, 160 to read).

**Re-probe (f9ece4b18d).** The landed half holds: a missing program at 85 cites §1985:X.5.2.4 GR3 and a recursive CALL GR15, and a
subscript out of range, a zero divisor, CANCEL of an active program and a category-mismatched linkage item print nothing. New probes
(`E:/COBOL-coord/scratch/w20262428a/p85b/`): a nonconforming BY CONTENT argument and FACTORIAL(34) / 0 ** -1 in COMPUTE and IF print
nothing at 85.

**The sweep.** `RuntimeMessageEditionRatchetDriftTests` now parses the runtime with Roslyn and proves four shapes from the syntax: an
`EditionRule` argument or a literal beside an earlier edition's (its line, or the other arm of its conditional); an argument of a
checking-gated raise (an `ExceptionEngine`/`ExceptionState` member whose body is one `FatalIfEnabled`/`NonfatalIfEnabled` call or
forwards to one, to the fixed point; `ArgumentError`, which terminates a COBOL-85 run with its detail, is not one); a `throw new` .NET
invariant exception; an attribute argument. Every other line is an entry of `runtime-message-2023-ratchet.json`, keyed
`path#Type.Member`, with its count and `at85`, the reading of why a COBOL-85 run never prints it: 177 lines in 108 members (was 280
lines in 64 files with no reading). Planted counterexamples pin each shape and each counted one.

**What the reading found (fixed).** A sibling module's registration fault (ABI skew, a failing registrar) and a duplicate
program-name cited §2023 to a COBOL-85 CALLer; `ProgramCatalog` now asks its run unit's `EditionRule` (§1985:X.5.2.4 GR3,
§1985:X.1.3.8.1). The run unit's epilogue runs after the main frame is popped, where `EditionRule` answered "later" for every run
unit, so the implicit CLOSE's composite failure cited §2023:14.6.11; the context outside every activation now takes the main
program's edition (`ModuleStack.PushMain`) and the message cites §1985:VI.6.24.4 GR2 at 85.

**Decision.** The .NET host's landing and activation messages cite COBOL-2023's rules at every edition (no COBOL source states a host
call); the run unit's first module failing to load has no element to choose an edition by.

**Self-review.** Architecture: one sweep, the register is data, the edition answer stays `ExceptionEngine.EditionRule`; the root
context is still written only by `ModuleStack`. Full code: the gated-raise set is derived from ExceptionState's own syntax, not listed
by hand. Duplication: the 85 CALL rule text is the one `CallEmitter.SiteRulesText` already hands. Performance: none on a hot path.

**Tests.** RepoDrift `RuntimeMessageEditionRatchetDriftTests` 2/2; Unit (ActivationContext, ModuleRegistration, ModuleStack,
RunUnit filters) 977/977; Conformance (RunTimeMessageEditionCitation, RunTimeLocateFault, InterProgramFileDifferential,
EditionCitationNetDrift) 56/56.

