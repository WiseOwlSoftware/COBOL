# DESIGN — conditional-compilation directives inside COPY (merged text-manipulation driver, ISO §2023:7.2.1)

> **STATUS: IMPLEMENTED.** Subsystem deep-dive for merging the conditional-compilation (CC) and
> COPY text-manipulation stages so directives INSIDE copybooks are processed (ISO §2023:7.2.1). Design SSOT; the plan
> (`REARCHITECTURE_PLAN.md` §0) points here. Keep current with the code. The merged
> `TextManipulationDriver.Manipulate` driver is the one entry of the stage: conditional compilation always runs with the
> copybook engine.

## §1 The defect

ISO §2023:7.2.1 orders the text-manipulation stage: **Step 1** incorporate COPY library text (false-path IF/EVALUATE
lines, *including* COPY'd text, may be omitted); **Step 2** process DEFINE/IF/EVALUATE + variable substitution +
PUSH/POP + COPY REPLACING, in encounter order over the expanded group; **Step 3** REPLACE; **Step 4** COBOL-WORDS.

The current greenfield pipeline (`TextStages.Preprocess`) runs **CC (Step 2a) BEFORE COPY (Step 1)** —
deliberately, so a main-source `>>IF` can gate a `COPY` statement. Consequence: a `>>DEFINE`/`>>IF`/`>>EVALUATE`
**inside a copybook** is never processed — it survives COPY expansion and reaches the lexer as a stray token
(**verified:** a copybook `>>IF` → `COBOL0001: unexpected '>'`). Steps 3/4 (REPLACE, COBOL-WORDS) and Step 2d
(COPY REPLACING) follow the selection of the lines (§3.2).

## §2 What must be preserved (verified firsthand)

1. A main-source `>>IF USEIT = 0` gating a `COPY` → the COPY is skipped (prints the un-copied value).
2. A **missing copybook in a false branch** must NOT error (today it works because CC blanks the false-branch
   COPY line before `CopyProcessor` runs). **This is why a simple order-swap (COPY-first) is unacceptable** —
   it would expand the false-branch COPY and raise a spurious COBOL3620.
3. One entry point: `TextManipulationDriver.Manipulate`, over the mapped text and a `CopyProcessor`. There is no
   conditional-compilation-only or COPY-only entry; the unit tests that need only the resultant text ask through their own
   helper (`tests/WiseOwl.Cobol.Tests.Unit/TextStageEntries.cs`).
4. The H3 line-count-preserving discipline: the five downstream directive-collection stages
   (TURN/PROPAGATE/REF-MOD/FLAG/COBOL-WORDS) run AFTER, on the final expanded text; the `linesBefore` baseline is
   captured after the merged driver. The merged driver itself changes line counts (COPY inserts lines) — it runs
   BEFORE the baseline snapshot, exactly where CC+COPY run today.

## §3 Mechanism — one interleaved recursive driver (owner-directed)

A new greenfield class **`CopyConditionalProcessor`** fuses the CC branch-selection state machine with COPY
expansion into ONE pass with **shared directive state**, so:
- an emitting-branch `COPY` is expanded and the copybook's incorporated text is fed through the SAME pass (so
  copybook `>>DEFINE`/`>>IF`/… are processed, with the DEFINE table shared across the copybook boundary);
- an omitted-branch `COPY` is DROPPED (never expanded → constraint §2.2 holds);
- a main-source `>>IF` still gates a `COPY` (constraint §2.1) — the driver reaches the `>>IF` first and its
  false branch omits the following COPY line.

This is the spec model (Step 1 flatten ⊕ Step 2 CC, processed in encounter order over the expanded group)
realized lazily so false-path COPYs are never incorporated.

### §3.1 Shared state (`CcState`)

A per-run object threaded
through recursion: the `defines` map (DEFINE/OFF/OVERRIDE), the `>>IF`/`>>EVALUATE` frame `stack`, the
`FlagState.Scan` (the frontend-inline FLAG options b/c), and the shared `CompileTimeExpressionEvaluator`. One
`CcState` per compilation group; recursion into a copybook shares it (so a copybook DEFINE is visible to
following main-source directives — spec Step-2 encounter order).

### §3.2 COPY expansion reuse

The copybook mechanics stay with `CopyProcessor` (`NormalizeCopybook` fixed→free, the circular/`MaxCopyDepth` guards),
which asks three types of its own: `CopyTextLocator` finds and reads the library text
(`FindCopybook`, `ReadLibraryText`), `ReplacingOperandReader` reads the REPLACING phrase's operands and
`ReplacingMatcher.ApplyReplacements` applies them, the same reader and matcher the REPLACE statement
(`ReplaceStatementProcessor`) uses. The merged driver calls a NEW `CopyProcessor` method
that resolves ONE COPY statement at a given position (`ResolveOneCopy`): parse name + REPLACING (to the terminating period,
possibly multi-line), resolve, normalize, and return the library text AS WRITTEN with the operands (`OneCopyResult`), neither
replaced nor recursively expanded; the merged driver recurses so nested COPY *and* nested CC both process.
`alreadyIncluded` + `depth` thread through for the GR12 circular / depth-20 guards.

**The lines are selected before REPLACING compares them.** `Run.RenderCopybook` first renders the library text (its directives
act, the lines of each false path are omitted), then has `CopyProcessor.Replace` apply the REPLACING phrase to what is left
(`Run.ReplaceSelected`). §2023:7.2.1 step 1 lets the lines of a false path "be omitted from the expanded compilation group",
which is before step 2 replaces, and §2023:7.3.16.4 GR3 omits them from the resultant text; so an omitted text-word matches
nothing, and the text-words on both sides of an omitted block are contiguous (determination D-FALSE-PATH-NOT-COMPARED).
Three facts follow the text through the replacement:
- *the lines the run recorded inside the library text* (the directive encounters, the compilation-variable events, the nested
  inclusions of a refused COPY) move by `ReplacingMatcher.LineMap`, the same map REPLACE uses;
- *the consumed directive lines and the omitted lines inside a match* keep a line of their own (`LineOrigin.StandsAlone`), so a
  constant entry after a DEFINE that the match ran across still stands after it;
- *the division the text goes on in* is read from the REPLACED text (`ExpandCopiesOneLevel` gives a `DivisionCursor` the
  text the driver returned), because the replacement can write a division header.
What is judged on the library text as written is what the text rules so: the syntax of its false paths (§3.2c), a directive
inside a statement (§3.2b) and a COPY statement in it (§2023:7.2.3.4 GR10), a false path's included.
At COBOL-85, which has no conditional compilation, the library text is replaced and then rendered.

### §3.2b A directive never stands inside a COPY or REPLACE statement (§2023:7.3.3 SR8b

The driver ends its text block at every directive line, which is also the only place it can SEE the violation: before it
flushes, `Render` asks `StatementCursor.OpenStatementAt` whether the text since a COPY or REPLACE keyword has reached its
separator period (the §3.2a words, pseudo-text delimiters toggling, so a period inside pseudo-text ends nothing). The open
statement's text is carried from its keyword across further directive lines, so a statement split by several is reported at
each (COBOL2697, `DirectiveDiag.WithinStatement`). The directive then takes effect like any other (superset-continue),
and a truncated COPY still draws its own COBOL2449 after it.

A `>>SOURCE FORMAT` line never reaches `Render`: logical conversion DISCARDS it (§2023:6.5 GR1) and leaves a blank
line, with its physical line recorded in the text's `ReferenceFormatMap.DirectiveLines`. `Render` therefore asks, of each
BLANK line, `CopyProcessor.IsDiscardedFormatDirective(origin)` — the map registered under the line's file, which is the
main source's or the library text's own — and puts the same `OpenStatementAt` question over the pending block WITHOUT
flushing it (the discarded line takes nothing from the text). One question, one answer, whichever stage consumed the
directive. Inside pseudo-text the diagnostic also quotes §2023:7.2.3.3 SR10 / §2023:7.2.4.3 SR10 (`OpenStatementAt`'s `InPseudoText`).

### §3.2c Step 2b and the false path: the constant entry with a FROM phrase, and the syntax of omitted text

**Step 2b before step 3.** §2023:7.2.1 (§2002:7.1, §2014:7.2) substitutes compilation-variable values into constant entries
in step 2, in encounter order, and applies the REPLACE statements in step 3, so no REPLACE operand reaches the
compilation-variable-name of a constant entry's FROM phrase. The binder reads the value where the entry stands from the
DEFINE timeline (`ConstantOperandEvaluator.BindConstantFrom`), which is step 2's encounter order; the text stage's share is
to keep REPLACE off the name. `ConstantEntryFromPhrase` is the one recognizer of such an entry in text-words
(`{1 | 01} constant-name-1 CONSTANT [IS GLOBAL] FROM word`, §2023:13.10.2, the level-number and name included so a
`SUBTRACT CONSTANT FROM X` of an edition or a COBOL-WORDS table where CONSTANT is no reserved word is not one).
`ApplyReplaceStatements` asks it for the offsets of the substituted operands in the conditionally-processed group
(`SubstitutedOperands`, pseudo-text skipped) and hands them to `ApplyReplacements`, where no whole or partial operand matches
such a word. `ReplaceLineMap` replays the same pass, so the line map agrees. COPY's replacing actions are step 2c,
interleaved with 2b in encounter order: a COPY statement is met before the library text it incorporates, so they pass no
substituted offsets, and a REPLACING operand can write the name a constant entry of the library text takes its value from.

**An element is correct as written, not as replaced.** §2023:7.2.1's list ("shall be syntactically correct in the initial source
text and library text") reaches the compiled path too, where COPY REPLACING or REPLACE could turn an incorrect element into a
correct one. `ApplyReplacements` therefore has `ReplacedElementSyntax` judge the literals and the constant entries with a FROM
phrase that a match touches, before the replacement is written; an incorrect element no match touches is still in the text for
the parse to report. `ConstantEntryFromPhrase.At` also recognizes an entry whose level-number, constant-name or GLOBAL is a tag
(`01 :N: CONSTANT FROM V.`), where a sentence begins with a number or a colon, which no statement does. What the replaced text
does not hold (the period after the COPY statement) is left to the parse.

**The false path keeps the syntax rule.** §2023:7.2.1 requires COPY statements, compiler directives, alphanumeric, boolean and
national literals, the fixed and floating indicators and constant entries specifying a FROM phrase to be "syntactically
correct in the initial source text and library text". Step 1 lets the lines of a false path "be omitted from the expanded
compilation group"; it does not lift that rule. `Render` collects each run of omitted ordinary lines and, at the next
directive line or the end of the text, hands it to `FalsePathSyntax`: COPY statements are parsed by
`CopyProcessor.CheckOmittedCopyStatements` (the parse of an included statement, without locating its library text, so a
false-path COPY of a missing text is still no error), each literal text-word outside them by `InitialTextLiterals.Of` (below; the
text of an embedded EXEC block is another language and is skipped), and each constant entry with a FROM
phrase by its general format (COBOL0001, the parse error the same entry draws on a compiled path). Compiler directives in an
omitted branch are judged by this driver, which refuses a `>>` line that heads no directive of the edition (kb/Work PB8235) and asks the operands the rules of their written form (DESIGN-compile-time-expressions.md, kb/Work PB8237), and indicators by logical conversion, which reads every line. A debugging
line is left alone: without WITH DEBUGGING MODE it is a comment line.

**The literals no token stream holds.** The same sentence covers "the separators required to distinguish them". A literal the lexer
reads is judged there; text manipulation takes the others away first, and `InitialTextLiterals` judges each where that happens, with the
lexer screens' own bodies: `LiteralScreen.ReportIncorrect` (COBOL5563 for an open literal, COBOL0900 for a literal of a later edition, the content rules) and
`SeparatorRule.LiteralViolations` (COBOL2633 and COBOL2631 / COBOL2632, the characters beside the delimiters). Its four callers are
`FalsePathSyntax` (the false path), `StatementCursor` (every literal of a COPY or REPLACE statement, pseudo-text included, whether or not it matches or lands anywhere, a literal of pseudo-text held to a text-word's length and not a literal's; at COBOL-85 its
closing and separators alone), the directive loop of `Render` (the operand of each directive line, in either path, when the directive drew no error of its
own; PAGE has comment-text) and `ReplacingMatcher.ApplyReplacements` (the text before a replacing action: a missing separator the action
removed is reported, one that is still there is left to the later stage; the content of a literal the action takes away is `ReplacedElementSyntax`'s). COBOL-85 has no such sentence, and there only the literals of the
statements are judged (§1985:XII.3.4 GR9).

### §3.2a Text-words — the one scanner under COPY and REPLACE

Everything the text-manipulation stage does is decided over §2023:7.2.2.5 TEXT-WORDS, and ONE type forms them:
`TextWordScanner` (`src/WiseOwl.Cobol.Frontend/Preprocessor/TextWord.cs`). A space or a carried comment-entry line is no text-word, and no comment is ever met here (the §2023:6.5 logical conversion removed them all, and below 2002 `*>` is an ordinary text-word); the
colon and parentheses are separator text-words outside literals; a period, comma or semicolon separates only when
a space (or a line end, or a closing `==`) follows (§2023:8.3.5 2)/3)), so `Z,ZZ9` and `ZZ.ZZ` are one word; a literal
is ONE word from its prefix (`X" N" NX" B" BX"`) through its closing delimiter with doubled quotes inside; `&` is a
word of its own; `==` is the pseudo-text delimiter; a line that begins `>>` is ONE `DirectiveLine` element only where
the edition has compiler directives (`EditionInfo.HasCompilerDirectives`, from 2002, §2002:7.2.2 SR2): below it the line is ordinary text-words
(§1985:III.2 GRL4.3), so pseudo-text may hold it (§1985:XII.3.3 SR3, SR4) and every scanner call takes that answer. Its three consumers:

- **Locating COPY and REPLACE** — `FindStatementKeyword(text, pos, keyword, edition, onGlued)` returns the next text-word
  `COPY` / `REPLACE`, so it cannot fire in a literal, a comment, a directive line or a longer word, and a REPLACE is
  found wherever it stands, not only first on a line (§2023:7.2.4.3 SR1); a keyword glued behind
  `.`/`,`/`;` forms no text-word and is reported (SR2: COBOL2451 for COPY, COBOL2449 for REPLACE).
- **Parsing the statements** — `ParseCopyStatement` reads the §2023:7.2.3.2 general format in order
  (`{text-name-1 | literal-1} [{OF|IN} …] [SUPPRESS [PRINTING]] [REPLACING …] .`) through a `StatementCursor`, and
  the REPLACE statement uses the same cursor and the same `ParseReplacingOperands`. A statement ends at its
  SEPARATOR period (§2023:7.2.3.4 GR6), never at a `.` inside pseudo-text or a literal; a word out of order is
  COBOL2449, SR4/SR5 literal forms COBOL2450, a COPY within a COPY statement COBOL2451 (SR1), and a literal its
  line ends inside COBOL5563, named by the cursor as it consumes the text-word and standing as the statement's one
  error (`LiteralScreen.ReportUnterminated`, the lexer's own question). Each operand
  pair is screened by ONE `ScreenOperandPair` against its statement's `OperandRules` row — the §2023:7.2.3.3 / §2023:7.2.4.3
  content rules are word-for-word twins (COBOL2572) — and `ReadOperand` checks the §2023:8.3.5 SR6 separation of each
  `==` (COBOL2573). The screen is the EDITION'S (`OperandScreen` holds the `EditionInfo`): the longest text-word is `EditionInfo.MaxTextWordLength` (322 at 2002, §2002:7.1.2.2 SR11 / §2002:7.1.3.2 SR9;
  65,535 from 2014; 1985 only "must allow" 322, §1985:XII.2.3 SR8, and takes 65,535), the characters of EVERY operand are
  judged by ONE question, `OperandScreen.Characters`, by what the operand's form is made of: a pseudo-text text-word below
  2014 is a sequence of COBOL characters (`EditionInfo.TextWordsAreCobolCharacters`, `TextWordCharacters`), each word of a
  word-1 / word-2 or identifier operand is a COBOL word at every edition (§1985:XII.2.3 SR6, §2002:7.1.2.2 SR10,
  §2014:7.2.2.2 SR10) and asks the one COBOL-word character rule (`WordCharacterScreen.CheckWord`, the token walk's and
  the text-name's), and a literal is judged by none, and a COPY REPLACING
  identifier operand keeps the restrictions of §2002:7.1.2.2 SR9 / §2014:7.2.2.2 SR9 (`OperandScreen.Identifier`): five identifier
  formats only and intrinsic function references only, in the operand and inside it (`ReplacingIdentifierFormats`, which asks
  `IntrinsicFunctionNames`, the edition's list of names, of the word behind FUNCTION), and no arithmetic expression as a subscript
  (`ReplacingIdentifierSubscripts`). The screen judges words: what only a declaration would show (a user-defined function written
  without FUNCTION, an object property) is accepted. All are COBOL2572. A directive line CONSUMED before the operand is read leaves only a blank
  line, so the operand screen cannot see it; §3.2b's driver check does (§2023:7.3.3 SR8b, and names §2023:7.2.3.3 SR10 /
  §2023:7.2.4.3 SR10 when the open statement stands inside pseudo-text. The LEADING / TRAILING phrases are gated at their
  introducing edition by constructs row `replacing-partial-word-2002` — ONE check, `OperandScreen.PartialWord`, asked
  by `ParseReplacingOperands` for both statements, once per statement. The statement's OWN phrases
  that 1985's `COPY text-name [{OF | IN} library-name] [REPLACING …]` did not have are gated by ONE method,
  `CopyProcessor.GateCopyPhrase`: each literal written as text-name-1 / library-name-1 (`copy-literal-name-2002`,
  asked by `ReadCopyName`) and the SUPPRESS phrase (`copy-suppress-2002`, asked by `ParseCopyStatement`) —
  COBOL0900 below 2002, an error under `--permissive` too (VCR row 7.44).
- **The REPLACE states** — `ApplyReplaceStatements` parses format 1 `REPLACE [ALSO] …` and format 2
  `REPLACE [LAST] OFF` and drives `ReplaceStates` (§2023:7.2.4.4 GR4–GR7): the active operands plus a LIFO stack of
  inactive ones; ALSO pushes and activates current-then-pushed operands, LAST OFF pops, a plain format 1 or OFF
  cancels the queue. ALSO/LAST are gated by constructs row `replace-also-last-2002`.
- **Matching** — `ApplyReplacements` compares text-words with `TextWord.MatchesForReplacing`, the ONE
  implementation of §2023:7.2.3.4 GR9c / §2023:7.2.4.4 GR8c: character-strings case-insensitively; literals by prefix
  (case-insensitive), content un-doubled, the quotation symbol not compared, content case-SENSITIVE in `"…"` and
  `N"…"` and insensitive in the hexadecimal and boolean formats. Separator commas/semicolons are dropped (c) 1.).
  What the action PRODUCES is judged in the resultant text by the statement's `ResultRule` (`ReplacingResultScreen.Judge`:
  §2023:7.2.3.4 GR13 / §2023:7.2.4.4 GR9; no COPY statement, REPLACE statement (REPLACE only), SOURCE FORMAT directive or comment;
  a blank line cannot arise, §2023:6.5 GR2 discarded it; COBOL2574), because a replacement forms text-words with the text beside
  it: `CO(4)PY` is a COPY statement once `(4)` is replaced by nothing. An element is the action's unless all of it was copied
  from the initial text, where it was already that element. A COPY or REPLACE statement the action introduced is reported at the
  match and left out through its period. A COPY with REPLACING met inside library text is COBOL1640 (GR12), and at COBOL-85 a COPY
  statement of the library text that the produced text still holds is COBOL0900 (§1985:XII.2.4 GR12).
- **Locating library text** — `FindCopybook` over `LibraryPlaces()` (the working directory, then each configured
  search path) and `LocateInLibrary` (as spelled, then — unless the FILE NAME holds a period —
  `.CPY .CBL .COB .cpy .cbl .cob`): the DOC-A.1-40
  determination; the source file's own directory is not searched, and a text not found is COBOL3620 on every path.
 The libraries a compilation has available are the default library and each library a COPY
  statement of the group names with OF/IN that a place holds (`FindCopybook` reports it); `CountLibraries` refuses at 85
  each unqualified COPY of a group that names one, the ones met before it waiting for it (§1985:XII.2.3 SR1, constructs
  row `copy-unqualified-text-name-2002`).
- **Operands as written** — a REPLACING operand is read as the `MappedText` of the place it was written at
  (`StatementCursor.Slice`), so a whole replacement of pseudo-text-2 is written with `OriginWriter.AppendLaidOut`: it
  stands at the replaced text and is laid out where pseudo-text-2 wrote it (the area rule is
  DESIGN-frontend-grammar's). identifier-1/identifier-2 is read whole — qualifiers or a function-identifier's name, then
  every parenthesized group — and every line an operand that is not pseudo-text introduces takes the
  replaced line's indicator.

A fixed-form debugging line reaches the stage as `TextCarrier.DebugLine.Text` (`*>` plus the Unicode
noncharacter U+FDD0) + its text; the scanner skips only the carrier, so the line's text-words take part in matching (the
COBOL-85 rule) while no comment a programmer writes can be mistaken for one. The lexer later reads the carrier as the
hidden `DEBUG_LINE` marker and `DebuggingLineRewriter` keeps or hides the line's tokens.

### §3.3 The `leave*` flags + the collection stages

The driver keeps the exact `leave*` behavior: an emitting-branch `>>TURN`/`>>PROPAGATE`/`>>REF-MOD-ZERO-LENGTH`/
`>>FLAG-02`/`>>FLAG-14`/`>>COBOL-WORDS` survives to its downstream stage; an omitted-branch one drops; the FLAG
options b/c update the shared `FlagState.Scan`. REPLACE (Step 3) runs after the whole interleaved expansion
(`ReplaceStatementProcessor.ApplyReplaceStatements` over the merged text); the five collection stages + COBOL-WORDS run
unchanged on the final text.

### §3.4 Copybook reference format (§2023:7.3.24.3 GR3 / GR5)

`NormalizeCopybookMapped` runs library text through the ONE §2023:6.5 walker the main source uses
(`LogicalLineConverter.NormalizeToFreeFormMapped`), starting in the format in effect for the COPY statement (GR3).
Every normalization reports a `ReferenceFormatMap` (the format of each physical line); `TextStages.Preprocess` registers
the compilation group's map with `CopyProcessor.RegisterReferenceFormat`, each library text's map is registered as it
is normalized, and `ResolveOneCopy` asks the map of the text holding the COPY at the COPY's origin line
(`ReferenceFormatMap.LibraryTextDefaultAt`: a stated or inherited format, or a DETECTED fixed one, is handed on; a
text detected free hands nothing on and the library text is detected on its own — CONFORMANCE.md DOC-A.1-158). The
copybook's own `>>SOURCE FORMAT` segments are resolved within it and the COPY's text was converted on its own, so
GR5's revert holds by construction.

### §3.5 The origin map

Every stage of the chain that CHANGES the line count or the columns is MAPPED, with no exception (the `--nist`
placeholder substitution, `NistPreprocessor.Process`, included): it takes and returns a
`MappedText` (the text plus ONE `LineOrigin` per `Split('\n')` piece — the invariant the constructor asserts), and its
string overload is the mapped one's `.Text` (one implementation, never two). A `LineOrigin` is the piece's ordered list of
`OriginSpan(ResultColumn, SourceOrigin(File, Line), SourceColumn)`: the characters from a resultant column on came
from that physical line, starting at that PHYSICAL column (an index of the line as the file holds it, so a TAB counts
one, as in the user's editor). The piece is NAMED by its first span's line (`LineOrigin.Origin`: the
origin of the first content written into it), and `LineOrigin.Locate(column)` is the one place a resultant column
becomes a physical one. `OriginWriter` assembles the outputs: a slice of a mapped input keeps the input's spans,
rebased to the column it lands on; text a stage writes itself (a REPLACE or COPY REPLACING replacement, a COPY statement left in place) is a PLACED stretch
(`OriginSpan.Placed`): it is at no column of the source line, so every character of it stands at the one position of the text it replaces
(`MappedText.PointAt`), and a diagnostic on it names the replaced word's position while its message names the replacement's word. The stages and their splice rules —
- the reference-format conversion (`LogicalLineBuilder`, fed a `TextSite` per physical line:
  the program text's start index in the expanded line and the line's `ColumnMap`) BEARS the spans: a fixed-form line's
  program text maps from position 8, a free-form line from position 1, a line that held a tab or a supplementary-plane
  character gets a span wherever the physical columns (character positions) stop running one for one, and a continuation join appends the continuation's own span (its line,
  and the column of its first appended character — the one after its opening quotation symbol for a literal), so the
  joined line keeps its head line's NUMBER while every fragment keeps its own line and column; a discarded
  `>>SOURCE FORMAT` directive line keeps its slot;
- the CC driver's `Render(MappedText)`: an omitted or directive line keeps its own origin (a blank output line), a
  block keeps its lines', a copybook expansion the copybook's (through `RenderCopybook(MappedText, depth,
  lineOffset)` — the offset is where `ExpandCopiesOneLevel` splices the expansion, which lets the driver name the
  output-frame line of every directive it meets, the DIRECTIVE ENCOUNTERS the §2023:14.9.28.4 GR14 fixed point keys its
  implicit PUSH ALL / POP ALL to; `DESIGN-frontend-grammar.md`);
- `CopyProcessor.ExpandCopiesOneLevel(MappedText)`: the text before a COPY keeps its origins, the two framing
  newlines belong to the COPY statement's own line, the incorporated text carries the copybook's path and physical
  lines (`NormalizeCopybookMapped` — a fixed-form member's continuation joins are tracked exactly like the main
  source's) — and `ResolveOneCopy`, `OnNonPseudoTextOperand` and every COPY / REPLACE statement diagnostic report at
  `MappedText.LocateAt(position)` (the file, line AND column of the position they are looking at), the CC
  `DirectiveDiag` at the directive's indicator, never at an ordinal of the text being processed. `MappedText` has no
  accessor that answers a position with a column-less `SourceOrigin` (`SourceLineMapTests`);
- `ApplyReplaceStatements(MappedText)` / `ApplyReplacements(MappedText)`: a REPLACE statement's own lines vanish
  from the resultant text; kept text keeps its origins, a replacement's text takes ONE span at the position of the
  text it replaced (the only honest answer for synthesized text), and the text after it on the line keeps its own
  columns. A line that `StandsAlone` inside a match (a consumed directive, an omitted line) is written back on its own line after
  the replacement. `ReplacingMatcher.LineMap` is the same pass over line-index origins: where each input line lands in the
  resultant text (the directive encounters' resultant lines), asked by COPY's REPLACING and by `ReplaceLineMap`;
- `NistPreprocessor.Process(MappedText, testName)` (under `--nist` only, after COPY and REPLACE): every CCVS
  placeholder substitution goes through ONE loop (`RewriteMatches`) that appends the text between matches as a slice
  of the input and the substitute as text at the position of the placeholder it replaces, so a substitute longer or
  shorter than its placeholder (`XXXXX058` → `"CONTROL"`, `XXXXX083` → `DOTNET`), a deleted card (`XXXXX069`) and the
  rewrite inside a SELECT entry (`RewriteRegions`, which maps the entry's slice and splices it back) all leave every
  later character at its physical column. Placeholders in COPY library text are substituted after the copybook's
  lines are spliced in, so they carry the copybook's file and line (`DiagnosticPositionTests`).

`TextStages.Preprocess` returns the final `MappedText`, publishes `FrontendResult.LineMap` (`SourceLineMap`: resultant
line → origin; `Locate(line, column, fallbackFile)` is the ONE conversion to a 0-based `SourceLocation`) built from
the NIST stage's output, asserts the six directive stages are line-count preserving, and hands the map to the parser listener
(`CobolErrorListener` — which also stopped reporting every syntax error one line late), to the directive stages'
diagnostics, and (via `CompilerDriver` → `EditionContext.LineMap`) to the binder's diagnostic cursor and
`EXCEPTION-LOCATION`. The `>>TURN` / `>>FLAG` / `>>REF-MOD-ZERO-LENGTH` event lines are compared with token lines
and therefore stay in RESULTANT space — the map is consulted only at the user-facing boundary. Consumer side:
`docs/VALIDATION_DESIGN.md` §2 "Positions".

### §3.6 What text manipulation asks of the edition

COBOL-85 and the editions from 2002 differ in three rules of this stage, each asked of the targeted edition at ONE site:

- **A REPLACE statement's place.** §1985:XII.3.3 SR1 requires a separator period before it (or the start of a separately compiled
  program); §2002:7.1.3.2 SR1 allows it wherever a character-string may stand. `ApplyReplaceStatements` asks the constructs row
  `replace-anywhere-2002` of a REPLACE that `FollowsSeparatorPeriod` does not accept. It asks the COPY-expanded text, whatever file each
  character came from: a COPY statement and its period are not part of the resultant text, so a REPLACE that begins
  library text follows what preceded the COPY statement. It reads the last text-word before the REPLACE, so a comment, a comment-entry carrier
  and a debugging line's carrier are spaces to it.
- **COPY in library text.** §1985:XII.2.4 GR12 forbids it; §2002:7.1.2.3 GR14 allows it without REPLACING. `ResolveOneCopy` asks the
  row `copy-nested-library-text-2002` of the library text it has read, and reports at the OUTER statement. Below 2002 the one
  report speaks for the REPLACING arm (the 2023 GR10 diagnostic) too.
- **The scope of a REPLACE.** §1985:XII.3.4 GR3 ends it with the separately compiled program, §2002:7.1.3.3 GR5 with the compilation
  group. `EditionInfo.ReplaceScopeEndsWithSeparatelyCompiledProgram` is the edition fact; below 2002 `ApplyReplaceStatements` cuts the text at each
  `END PROGRAM` header that closes no open program (`SeparatelyCompiledProgramEnds`, read as text-words so pseudo-text is never a
  header) and `ReplaceStates.EndScope` drops every statement in effect. A contained program lies inside its separately compiled program.

The word COPY as word-1 or word-2 of a COPY REPLACING phrase is refused by COBOL7006 at 85, 2002 and 2014 (§1985:XII.2.3 SR6, §2002:7.1.2.2 SR10,
§2014:7.2.2.2 SR10), and so are the compiler directive indicator `>>` (2002, 2014) and the floating debug indicator `>>D` (2002); the comment
indicator is a comment to the scanner and never a word. 2023 removed the word forms (COBOL0902); under `--permissive`, which still accepts them,
the 2014 set applies (`OperandScreen.CopyWord`).

A COPY in the phrase that begins a COPY statement is COBOL2451 instead, at every edition (§2023:7.2.3.3 SR1). `BeginsCopyStatement` tells the two apart by the general format: COPY is an
operand where BY follows the first operand, or the period or another pair follows the second. The COPY statement within ends the phrase and is the one error. A replacement operand that holds COPY is refused where it is
written and not applied, so COBOL2574 is left to the COPY a replacement forms. REPLACE has no such rule: a COPY statement in it is expanded before REPLACE is read.

### §3.7 The lines a replacement introduces

A debugging line reaches this stage as `TextCarrier.DebugLine.Text` plus its text, and `DebuggingLineRewriter` later keeps or
hides each carrier's line by the unit's WITH DEBUGGING MODE. A whole replacement whose pseudo-text-2 spans lines therefore has to write the
carrier on every line it introduces that is a debugging line, or the rewriter sees source. `ApplyReplacements` asks `IntroducedText` for
the text it writes, decided by the line the match begins on (`firstLineIsDebugging` covers a slice that begins inside a line):

- **The replaced text begins on a debugging line:** every introduced line is a debugging line (§1985:XII.3.4 GR11, §1985:XII.2.4 GR9,
  §2002:7.1.3.3 GR11, §2002:7.1.2.3 GR13); a carrier pseudo-text-2 wrote at its own start is dropped, because its first line lands on the
  replaced line.
- **It begins on a source line:** COPY and REPLACE keep the debugging lines pseudo-text-2 wrote, at every edition (GR9 / GR13: "only those
  text words that are specified on debugging lines where the debugging line is within pseudo-text-2 appear on debugging lines"). For
  COBOL-85's REPLACE the text is open: its GR11 (§1985:XII.3.4 GR11) can be read to give such a line the replaced line's
  indicator or, as the same sentence must be read in COPY beside GR9 (§1985:XII.2.4 GR11), to speak only of the
  additional lines a placement creates, and REPLACE's GR8 ("Debugging lines are permitted in pseudo-text") does not choose. CLAUDE.md rule
  1's precedence decides: GnuCOBOL keeps the line a debugging line, so §1985:VI.7.3 makes it a comment line when WITH DEBUGGING MODE is
  absent (determination `D-85-REPLACE-DEBUGGING-LINES`, docs/conformance/3/). Only an operand that is not pseudo-text takes the replaced
  line's indicator on every line.
- **A kept carrier after text on the replaced line starts a line:** when the introduced text begins with a debugging-line
  carrier and the line holds non-blank text ahead of the match, `ApplyReplacements` writes a line break before the replacement. The carrier
  makes every word after it on the resultant line debugging text, so without the break the library words ahead of the match would be hidden
  with it when the program is read with the debugging lines considered as comment lines (§1985:VI.7.3), and a unit WITH DEBUGGING MODE
  (the only unit whose source debugging lines run the §1985:VI.7.3 both-ways check) would be refused COBOL7061 at 85 for `COPY X REPLACING ==XX== BY == / D QQ==` into `DISPLAY "[" XX "]".`. Goldens
  `pb5472-copy-debugging-line-replaces-mid-line` and `pb5472-copy-debugging-line-replacement-needed`.
- The text after the match keeps the indicator of the line the match ENDS on (GR11 decides the introduced lines only). When the line the
  replacement ends on differs in kind from that line (a match crossing between a debugging line and a source line, either way) or a kept
  directive line intervenes, the rest starts a line of its own, with the carrier when the end line is a debugging line.

At COBOL-85 (`ReplacedTextIsLaidOutInFixedForm`) the resultant text is laid out in fixed-form lines, so a literal a replacement places on a
debugging line that the program-text area cannot hold from the margin of the area it begins in (65 positions in area A, 61 in area B; a
pseudo-text-2 literal keeps the area it was written in, literal-2 takes the replaced word's, §1985:XII.2.4 GR9) would be continued on a
debugging line: COBOL7039 (§1985:XII.2.4 GR9, §1985:XII.3.4 GR11). The area a pseudo-text-2 literal was written in is measured in
positions of the fixed-form line with every tab expanded (`ReferenceFormatMap.ProgramTextOffsetAt`, which inverts the line-entry stage's
`ColumnMap`; the formats of every text read travel into `ApplyReplaceStatements` / `ApplyReplacements` and the `StatementCursor`), never
in the file's physical column, where a tab counts one. The 2002 rules drop that error. A COPY statement written on a debugging
line writes its whole library text behind the carrier (`ExpandCopiesOneLevel`: `LineIsDebugging`, `AppendAsDebuggingLines`; §1985:XII.2.4 GR9).

### COPY names as user-defined words

Below COBOL-2002 a COPY statement's text-name and library-name are user-defined words, each of a disjoint set of its own: "All
user-defined words, except segment-numbers and level-numbers, can belong to one and only one of these disjoint sets"
(§1985:IV.4.2.2.1.1); 2002 made them system-names (§2002:F.2 item 135), `EditionInfo.CopyNamesAreUserDefinedWords`. `CopyProcessor`
alone resolves the statement, so `ResolveOneCopy` records each name written as a COBOL word (`CopyNameUse`, `CopyProcessor.CopyNames`;
a literal form is no word) with the line of the statement and the place of the name itself, `FrontendResult.CopyNames` carries them to `EditionContext.CopyNames`, and `CopyNameCensus` (built by
`CompilationGroupBinder.Bind`) assigns each to the program unit it stands in (the unit whose first token is the last at or before the statement's
resultant line, so a contained program's names are its own, §1985:IV.4.2.2.1.1 "excluding any contained program"). Each unit's binder
announces them FIRST through `UserWordDeclarations.DeclareUserWord` (`DeclareCopyWords`, kinds `TextName` and `LibraryName`), so the one
word-type funnel `CheckOneTypePerWord` refuses a data-name, index-name, paragraph-name, program-name, or the other COPY name spelled like
one (COBOL2692) at the second declaration.
The statement leaves its words out of the resultant text, so `EditionContext.CursorOf` makes the cursor of a name: the resultant line places the statement in its
unit, and `DiagnosticCursor.Consumed` holds where the word is written, at which every diagnostic about it stands (COBOL2692 here, COBOL0901 in `CobolWordGate.CheckCopyNames`).

## §4 Wiring (greenfield only)

`TextStages.Preprocess` makes ONE call, `TextManipulationDriver.Manipulate(normalized, copy, …)`, with a
`CopyProcessor` built from the compilation's copy search paths, and gets back the fully expanded text (COPY
incorporated, CC applied, REPLACE applied) with its source map. Everything downstream (NIST,
TURN/…/COBOL-WORDS, the H3 baseline) is unchanged. There is no second, COPY-only path.

## §5 Increments

- **Incr 1 — the merged driver, common case.** `CcState` extraction + `CopyConditionalProcessor` (CC
  branch-selection + emitting-branch COPY expansion + omitted-branch COPY drop + shared DEFINE state) +
  `CopyProcessor.ExpandOneCopy`. Wire into `Frontend`. Preserve §2.1/§2.2. Unit + conformance goldens (copybook
  `>>IF`, copybook `>>DEFINE` seen by main `>>IF`, main `>>IF` gating COPY, false-branch missing copybook).
- **Incr 2 — edges** (only if a probe/differential shows a gap): multi-line COPY REPLACING interleaved with CC;
  mid-line COPY; PUSH/POP across the copybook boundary; nested-copybook directives.

## §6 Tests

- **Unit** `CopyConditionalProcessorTests` — copybook `>>IF` (both branches), copybook `>>DEFINE` visible to a
  later main `>>IF`, main `>>IF` gating COPY (taken/omitted), false-branch missing copybook (no error), nested
  COPY with directives, the `leave*` survival (a copybook `>>TURN` reaches the TURN stage).
- **Conformance** `conformance:cases/_unassigned/cc_in_copy` (+ `.out`) — an observable end-to-end (a copybook
  `>>IF` selecting a VALUE, printed).
