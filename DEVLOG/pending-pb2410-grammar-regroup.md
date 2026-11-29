## PB2410: the parser grammar regroups by division; the core is the compilation-group skeleton

**The mechanism.** `CobolParserCore.g4` held 175 rules: the compilation-group skeleton, then the identification
division, the environment division, the procedure division and its nucleus statements, and, among the statements,
the identifier rules every fragment uses. DESIGN-architecture-review §8.4's target puts a rule in the fragment of the
clause or statement whose general format defines it, so the spec-grammar audit's clause → rule address equals the
clause → fragment layout. The core is now the five skeleton rules (`compilationUnit`, `compilationGroup`,
`programUnit`, `nestedProgram`, `endProgramHeader`) and the import list. Three fragments are new:
`CobolIdentification.g4` (34 rules), `CobolEnvironment.g4` (20 rules plus the SPECIAL-NAMES fragment, since §2023:12.3.1
lists SPECIAL-NAMES as a configuration-section paragraph; `CobolSpecialNames.g4` is gone) and `CobolProcedure.g4`
(92 rules). The 24 identifier rules (`dataReference` through `selfAndSuper`) went to `CobolExpressions.g4`, beside the
function-identifier it already held. The design's list of `CobolProcedure`'s contents did not name them, so §8.4 now
records where they went.

**The cut.** A scripted cut (scratch `w20262196a/split_grammar.py`) split the core into chunks, each a rule plus the
comments and blank lines before it. It asserted that the chunks reassemble to the source byte for byte, and wrote each
chunk to its fragment by rule name. No rule body changed. Only the comments that named a file a rule has left were
edited: the CobolOO, CobolData, CobolLexer and CobolParserCoreBase references, one cross-file "see" pointer, and the
OO header.

**The oracle.** `python scripts/arch/compare_oracle.py --parse --jobs 8` against base 8d53f124bf87:
`=== PARSE-ORACLE: IDENTICAL — 23835 cases (baseline 8d53f124bf87, new 8d53f124bf87-dirty) ===`. The build was 0
warnings and 0 errors, and ANTLR reported no diagnostic. The import list now spans two lines.
`GrammarRuleUniquenessDriftTests`, which landed with PB2292, is the drift assertion that no rule name is defined in two
files, so the import order decides nothing.

**The callers.** Six tests read one named grammar file, and each now reads the fragment its rules live in:
EditionReadDriftTests' recorded sites, DeclinedFacilityOperand, Table12StatementName, ScreenFacilityConstruct,
OperandWalkCoverage, and ReceivingOperandForm (which now also reads CobolExpressions, where the receiving forms are).
`gen-grammar-diagrams.ps1` renders every parser fragment by default. Its old list of nine was stale and omitted
CobolDeclined and CobolCommunication. Rendering CobolIdentification found that rr cannot read ANTLR's `~DOT` complement,
so the script draws it as the terminal "~DOT".

**The register.** The inventory rows whose code-location named a moved rule were re-sited through record_verdicts: the
old entry was retired by name and the new one added. 2023 took 138 rows (215 entries, GAP 1 → 1), 2002 took 54 (83,
GAP 1130 → 1130) and 1985 took 140 (237, GAP 0 → 0). `audit_witness_loss.py --check` reported 0 unexcused and 535
retired, GREEN. The landing closes no row (`closes_rows: []`, behavior-neutral).

**Open at the landing.** `code_read_landing.py` refuses the branch. 54 stored 1985 code reads name a rule in
`CobolParserCore.g4` or `CobolSpecialNames.g4`, and the rule now lives elsewhere. The remedy is the re-read
(`code_reads.py plan --edition 1985`, a reader and a refuter, `import --replace`), which needs a reader and refuter
slice that this implementer could not dispatch.

**Self-review.** Architecture: one mechanism, the fragment of each rule. No body moved twice, and the lexer stays one
grammar. Code: the six file-reading tests read exactly the rules they read before, plus CobolExpressions where the
identifier rules went. Performance: the generated parser's rule indices change and its ATN and decisions do not, as the
IDENTICAL oracle shows. Duplication: no rule is defined twice, and GrammarRuleUniqueness holds that.

**Targeted tests.** Unit, the whole project: `Passed! - Failed: 0, Passed: 43335`. RepoDrift: `Passed! - Failed:
0, Passed: 261`. Self-tests audit_grammar_optional_words and grammar_source: GREEN. semgrep verify: PASS. `work.py
check`: 5444 well-formed.
