# DESIGN: how rules, messages and citations vary by edition

Scope: how the compiler states that a rule of the standard differs between COBOL-85 (with its 1989 and 1993
amendments), COBOL-2002, COBOL-2014 and COBOL-2023, and how the refusal, its message, its citation and its reference
page follow from that statement. This document is a design; nothing in it is built. The measurements are of the tree
at `c8199e01e3`; the scripts that produced them are named in §2.

## 1. Recommendation

Do not build one rule object that carries the condition. Make the three things that are data into data, once, and
leave the condition as code that cannot report without that data in its hand.

1. **A rule store**: one file per diagnostic code, holding each rule of the standard that the code enforces. A rule
   has one or more *forms*. A form is the set of editions that state the rule in the same words, those words, and the
   citation in each of those editions. An edition that does not state the rule is named as absent. Every edition is in
   exactly one of the two lists.
2. **A check against the texts**: for every form, the gate finds the form's words under the form's citation in the
   transcription of each edition the form names. A form cannot claim 2002 with the words of 2023.
3. **One report call**: `Refuse(rule.At(edition), finding)`. The site supplies what it found in the program. The
   words of the requirement and the citation come from the form in force. `At` returns null when the edition does not
   state the rule, and an enum of forms when the forms differ in what they require, so the site cannot ignore either.
4. **No citation in a string**: an analyzer refuses the character `§` in a string literal outside generated code.
   This replaces the two analyzers that reason about how a citation string is chosen.
5. **The three registers stay, each for one kind of difference**: a construct that an edition has or lacks is a
   construct row (`ConstructRegistry`); a rule that a program can break is a rule entry (this store); what a valid
   program does is a behaviour row (`DialectBehavior`). Their citations all become the same checked type. A raw
   comparison of the edition year outside `WiseOwl.Cobol.Editions` is refused by an analyzer.
6. **Adding an edition is a column**: the list of editions is data. With COBOL 2027 in it, every rule entry,
   construct row, behaviour row and word row that does not yet state its standing in 2027 fails the check, after a
   tool has filled in every one whose words the 2027 text prints unchanged. The failures are the list of decisions.

Steps 1 and 2 of §7 are worth doing alone and cost little. §7 says where to stop after them.

The strongest argument against the design is in §5.4: of the eighteen defects examined, nine are not affected at all. A
gate asked on one path and not on another, and the wrong rule of the right clause, are errors of the condition, and
the condition stays code. The design removes one class completely (the words or the clause of another edition) and
makes a second detectable (the rule of another statement). It also costs a conversion of about 1,450 report sites.

## 2. What exists, measured

Scripts: `E:/COBOL-coord/scratch/fable-design/editions/sites.py`, `harvest.py`, `churn.py`, `sample.py`. Each
reads `src/` with regular expressions, so each count is of what the expression matches; where that undercounts, the
text says so.

### 2.1 Every mechanism that states an edition difference

| Mechanism | Where | Size | States | What forces agreement with the others |
|---|---|---|---|---|
| Construct row | `tests/version-matrix/constructs/`, generated into `Constructs.g.cs` and `ConstructRegistry.g.cs` | 347 rows; 53 `ConstructRegistry.Check` sites in 29 files; 102 availability questions in 55 files | the window (introduced, removed, obsolete, archaic), a display name, the code, four free-text citation fields | `ConstructRegistryDriftTests` (generated file equals the rows); `VersionMatrixTests` (each row's probe is refused and accepted where the window says). The citation fields are prose (PB787) |
| `EditionWindow` in other catalogs | `IntrinsicSig.Window`, `EcInfo.IntroducedIn` (through `ExceptionNameRule.Window`) | 2 catalogs | the window of a function, of an exception-name | one type, `EditionWindow.VerdictAt` |
| `DialectBehavior` | `src/WiseOwl.Cobol.Runtime/Control/DialectBehavior.cs` | 106 members; 144 `IsActive` sites in 86 files, 36 of them within six lines of a report | one year at which a rule changed, a title, two citation strings | nothing ties the row's year to the citations written in the two arms of the `if` at the site |
| Named `EditionInfo` predicate | `EditionInfo.cs` and its files by area, `EditionInfo.Source.cs`, `.DataDivision.cs`, `.Files.cs`, `.Procedure.cs` | 78 `bool` properties | a year comparison with a name, the text of each side cited in the comment | nothing |
| Raw year comparison | nowhere outside `WiseOwl.Cobol.Editions` and the run time's `DialectBehaviors` and `IsoCitations` | none | a condition | `EditionComparisonAnalyzer` (WOCA0010) refuses one |
| Grammar predicate | `Grammar/Core/*.g4` | 2 uses: `editionHasRetryPhrase()`, `editionHasExceptionCheckingPerform()` | a parse that depends on the edition, by construct row | the ledger in `DESIGN-version-conformance-pipeline.md` §2.3 |
| `EditionPlace` | `Frontend/Parsing/EditionPlace.cs` | 34 rows | a place (rule, token) where the edition's format prints no such word, by construct | the construct id is a generated constant; the place is written by hand (PB7959) |
| Word tables | `reserved-words.json`, `context-sensitive-words.json`, `cobol-words.json`, generated into `ReservedWords.Table.cs` and others | 459 reserved words with one column per edition; 91 context-sensitive words with one `introduced` year | whether a word is reserved or context-sensitive in an edition | generated from the JSON; the two tables are separate files joined by spelling |
| Citation chosen at the site | `EditionInfo.Cite`, `CiteRule`, `CiteFrom2002`, `CiteRuleFrom2002`, `CiteFrom2014`, `CiteRuleFrom2014`, `CiteByChain`, `CiteRuleByChain`, `CiteRemoved2014`, `CiteRuleRemoved2014` | 1,686 calls in 245 files (1,524 in the compiler, 146 in the front end) | up to four citation strings, by position | `EditionCiteAnalyzer` (a string chosen by edition goes through `Cite`); `EditionCiteSlotAnalyzer` (a `§2002:` string sits in the slot 2002 reads); `audit_code_citations.py` (each citation names a clause that exists; its AGREEMENT check holds the 2002 and 2014 citations to the same-words chain, the sites of one 2023 rule to one counterpart each, and lists the differences the texts justify in `scripts/spec/data/cite-agreement.json`). Where the words differ, nothing checks that the four name the same rule |
| Citation rewritten in the message | `EditionInfo.CitingInForce`, `RuleChains.Iso.g.cs` (9,245 lines: 2,881 rules and 1,317 clauses for 2002, 3,569 and 1,448 for 2014), `RuleChains.g.cs` (788 rules for 1985); `IsoCitations` is the run time's twin | every diagnostic record | at 2002 and 2014, each `§2023:` citation in the finished message text becomes the edition's own when the same words stand there | `iso_rule_chains.py --check`, `rule_chains.py --check`. A message with a citation the chain cannot derive is left unchanged, and only a test that draws that message sees it |
| `EditionRule`, `EditionCite`, and local tables | `Binding/EditionRule.cs`, `Binding/Model/EditionCite.cs`, `ArithmeticStatementRule`, `FromPhraseRules`, `IntrinsicCitations`, `BitAlignmentRule`, eleven private `Rule(...)` helpers | 51 and 22 references; 538 references to members named for an edition slot in 52 files | a citation per edition as a value, some keyed by a fact of the program (the file organization, the statement) | the types; each table has its own shape |
| Descriptor fields | `DiagnosticCatalog.cs`, 11,347 lines | 811 descriptors, 802 codes; `Rule1985` on 317, `No1985Rule` on 421, `Title1985` on 2, `Title2002` on 4, `Title2014` on 5 | a description of about 750 characters, a 2023 citation string, the 1985 rule or the reason there is none | `DiagnosticReferenceFactsTests` holds `tests/doc-facts/diagnostics/*.json` (836 files) equal to the descriptors; the reference pages are generated from those files |
| Inventories | `tests/version-matrix/inventory` (6,042 rows, 2023), `inventory-2014` (5,450), `inventory-2002` (4,872), `inventory-1985` (3,110) | 19,474 rows | per rule of an edition: a verdict, a code location, a test, the editions | `work.py check` and the inventory audits. 1,554 rows of 2023 are marked `restricts: yes`; no field names the code that refuses the violation, and 2,432 rows name one in their notes |
| Permissive and extensions | `EditionSeverityPolicy`, `NonstandardExtension` | 47 reads of `.Permissive` in 33 files; 7 `Extension(` sites | the severity of a removed construct under `--permissive`; a vendor extension | one policy function; one register |

### 2.2 How a refusal site matches edition, message and citation

`DiagnosticCatalog.X` is named at 1,803 places outside the catalog. 1,446 are report calls. By what the statement
holds (the script stops a statement at the first `;`, which an interpolated string may contain, so the last class is
overcounted and the others undercounted):

| The citation at the site | Sites |
|---|---|
| a Cite-family call with the citations of each edition written in place | 484 |
| a `§2023:` literal only; the message rewriter restates it at 2002 and 2014 | 230 |
| a chain call (`CiteByChain`) | 43 |
| a literal of one other edition (`§1985:` 41, `§2002:` 8, `§2014:` 2) | 51 |
| literals of several editions through a local helper | 12 |
| a rule value (`EditionRule`, `EditionCite`) or a named rule of `EditionInfo` | 7 |
| none in the statement: the message comes from a helper or a variable, or the citation follows a `;` | 626 |

Forty-six sites were read by hand (`sample.py`, seed 20261223: 32 of the binder and validation passes, 9 of the
preprocessor, 5 of the parser). All but four build the message as an interpolated string at the site. How the
edition is matched to the words and the clause:

| Pattern | Of 46 | Example |
|---|---|---|
| Citations of each edition by position, one requirement in 2023's words for every edition | 12 | `ReportEntryScreens.cs:397`: `CiteRule("§1985:XIII.3.9.3 SR11", "§2023:13.15.3 SR12", y2002: …, y2014: …)` |
| The same, with a slot filled by a citation the site never prints | 3 | `DataBinder.cs:4218`: the 1985 slot holds `§2023:13.18.63.3 SR19`, for a construct COBOL-85 lacks |
| A literal of one edition, right because the statement stands in a branch only that edition reaches | 7 | `FileSectionBinder.cs:476` cites `§1985:VII.3.3.3 GR4` in the `else` of a `DialectBehaviors.IsActive` test |
| A rule value or a helper that answers by edition | 7 | `CounterResolver.cs:219` (`LinageCounterRule`) |
| A `§2023:` literal left to the rewriter, or of a construct only 2023 has | 5 | `TurnDirectiveProcessor.cs:221` |
| Whole sentences chosen by edition (`Cite` over message text) | 4 | `ReferenceFormatDiagnostics.cs:247` |
| A private three-slot helper for a construct of 2002 | 4 | `ValidationClauseScreen.Rule(2002, 2014, 2023)` |
| No citation: the descriptor's title, or a finding only | 4 | `LexerErrorListener.cs:39` |

In no sampled site does a type or a check tie the words of the message to the edition of the citation beside them.

### 2.3 What the hand-written citations repeat

`harvest.py` reads the 1,372 Cite-family calls whose arguments are single string literals.

- They hold 1,117 distinct tuples of (1985, 2023, 2002, 2014). 162 tuples are written at more than one site (417
  calls; one tuple at 14 sites).
- 1,045 calls have exactly one citation in the 2023 slot. Their 2002 slot: 533 written by hand and equal to what the
  same-words chain derives, 367 written by hand where the chain derives nothing (the words of 2002 differ), 1 that
  differs from the chain. Their 2014 slot: 744 equal to the chain, 278 where the words differ, 1 that differs.
- 167 rules of 2023 are cited at more than one site; for 24 of them the sites disagree about the 2002 or 2014
  counterpart (`harvest-mismatch.txt`). Most disagreements are of form; they were not adjudicated one by one.

So about half of the 2002 citations and two thirds of the 2014 citations written by hand restate a fact the tree
already derives, and the 645 slots where the words differ are the places where a message that quotes 2023 may quote
words the edition does not have.

### 2.4 Diagnostics and rules

Counted from the `§2023:` rule citations (`SR`, `GR`) in the statement of each site, which misses citations built
elsewhere:

- 382 descriptors have a site that cites a rule. 252 cite one rule; 130 cite more than one (`ConstantEntryRule` 13,
  `DataClausePlacement` 12, `PointerOperandShape` 10, `StatementOperandRule` 9).
- 558 rules are cited. 80 are cited under more than one descriptor (six rules of §2023:8.8.4.4.3 under nine).
- By sites: 485 descriptors have one use site, 213 have two or three, 88 have four to nine, 19 have ten or more.

A code is therefore not a rule, in either direction, and the design must not pretend it is.

### 2.5 What drove the churn of the catalog as one file

`churn.py`: 691 commits in the file's history; in the last 30 days 135 commits that are not merges, of 137 touching
the file, which makes it the third most changed file under `src/`.

| What the commit changes | Commits (30 days) | Lines | Commits (90 days) |
|---|---|---|---|
| rewords an existing descriptor or changes its 2023 citation | 38 | 304 | 58 |
| changes the per-edition fields or the citations of other editions | 33 | 498 | 66 |
| adds a diagnostic | 20 | 576 | 93 |
| rewords with no citation touched | 17 | 70 | 50 |
| comments only | 17 | 43 | 35 |
| removes a diagnostic | 6 | 218 | 13 |
| a sweep of more than 400 lines | 4 | 4,010 | 10 |

In the last month 71 of 135 commits (53%) restate what an existing diagnostic says about its rule, and a quarter of
all commits change only what another edition calls the rule. New diagnostics are 15%. The file is one file, so every
one of these commits meets every other in a merge.

### 2.6 The defect class in the register

Of 5,223 notes of `kind: defect` in `kb/Work`, the titles of 465 match one of three expressions (a title search,
so an estimate): 242 say a message cites or names another rule, statement or edition; 181 say source is accepted or
refused at an edition that lacks or has the construct; 76 say a message or an expected-word list holds the words of
another edition. 81 of the 465 are open.

## 3. The four facts of a refusal, and where each is stated

A refusal has a condition (what the program did), an edition range (where the rule stands in that form), words (what
the rule requires) and a clause (where the edition prints it). Today the condition is code; the range is an `if`
around the code, through one of five mechanisms; the words are typed into the message at the site, almost always
from the 2023 text; the clause is a string in the same message, chosen by position or rewritten afterwards. The
descriptor repeats the words and the 2023 clause in prose, and the reference page prints the descriptor.

Three of the four are facts about the standard. They do not depend on the program, and they can be checked against
the transcriptions by a machine. They are written by hand at about 1,450 sites and nothing compares them with each
other. That is the root cause of the citation and wording defects in §5.

## 4. Alternatives

### 4.1 One rule object with the condition in it

Each rule of the standard becomes an object holding a predicate over the program, its editions, its clauses and its
message, and one engine evaluates all rules. Rejected:

- The condition reads the bound tree and the binder's state. The object that holds the editions and clauses belongs
  in `WiseOwl.Cobol.Editions`, below the front end; the predicate belongs above binding. One object cannot live in
  both, so the predicate would be attached somewhere else, and the pairing would again be a convention.
- Refusals depend on order: the first refusal of an operand mutes the rest (`EditionContext.Muted`,
  `NoteEntryRefusalReported`, the deferred lanes). An engine that evaluates rules as a set loses that, or rebuilds the
  binder's control flow as rule priorities.
- 485 descriptors have one site. For them the object is the site's code moved into a lambda, at the cost of moving
  all of it.

### 4.2 Keep the mechanisms; close the gaps with types and analyzers

`Cite` returns a `Citation` value in place of a string; an analyzer refuses a slot the chain derives differently;
another refuses raw year comparisons. This is cheap, and two parts of it are steps 1 and 2 of §7. It does not reach
the root cause: the four slots are still typed at 1,686 calls; the words stay 2023's whatever the slot says; the
reference page still knows only 2023 and 1985; and a new edition is a fifth positional argument at each call, with a
fallback (`y2014 ?? y2002 ?? later`) that prints something whether or not anyone decided.

### 4.3 The design of this document

The store of §6 holds the edition range, the words and the clause of each rule, checked against the texts. The
condition stays at the site. The site reaches the message only through the form in force. Constructs and behaviours
keep their registers, because the parser, the conformance pass and the run time each ask a different question of
them, and those registers work: none of the eighteen defects is a wrong window in a construct row that its matrix
test passed.

## 5. Eighteen defects, by structural cause

### 5.1 The table

"Build" means the compiler does not build or the store check fails; "test" means a check that runs over the
diagnostics the conformance cases draw; "no" means the design does not touch the cause.

| Note | Structural cause | With this design |
|---|---|---|
| PB787 | a construct row's citation is prose, appended to the message | build: the field is a checked citation, and prose has no place to go |
| PB7892 | the message's words are 2023's ("or a numeric-edited data item") at editions whose rule lacks them | build: a form's words are found in each edition it names; §2002:13.16.61.2 SR3 does not hold them |
| PB8103 | the same: "message-tag" in a class list printed at 2002 and 2014 | build, as PB7892 |
| PB8014 (STOP) | the citation of an edition names a rule that edition's text does not have | build: every edition of a form has a citation whose text is checked |
| PB8222 (placeholder) | a citation typed as text, `§15.x.2`, names no clause | build: no `§` in a string; a citation is a generated value |
| PB8222 (bounds) | the arity message prints the bounds of 2023 for a function that takes no argument before it | no: the finding is code |
| PB7893 | one citation, `SR5/SR10`, for every subject category and edition | build for the 2002 and 2014 halves (SR10 there holds other words); no for the choice of SR5 over SR2 or SR4 |
| PB870 | an inventory row's editions disagree with the construct row that gates it | build: the cross-check of §6.6 |
| PB8139 | a helper shared by CALL, INVOKE, WRITE and REWRITE words and cites for one of them | test: the rule's subject is the REWRITE statement and the report stands in a WRITE (§6.7) |
| PB8152 | a binder shared by NUMVAL-C and TEST-NUMVAL-C cites one function's clause | test, as PB8139, with the function as subject |
| PB8014 (RECEIVE) | the grammar reads the statement as another edition's format | no |
| PB8045 | the wrong syntax rule of the right clause | no; the quoted words make it visible in the case's expected output |
| PB8105 | an operand of DIVIDE refused by a walk that knows only the rule of arithmetic expressions | no: the clause of arithmetic expressions is a general subject and passes the subject test |
| PB789 | one `rule` parameter appended to two different refusals | no |
| PB7959 | `EditionPlace` listed the words an edition adds and not those it removes | no; the table stays hand-written |
| PB8236, PB8238 | the gate is asked on the selected path and not in text left out | no |
| PB879 | the rule is applied to a bound MOVE, and INITIALIZE builds none | no |
| PB895 | no gate existed | no; §6.6 lists restricting rules without an entry, and this rule is a definition |
| PB845 | a word-table generator exempts function names from the reserved set | no |

### 5.2 Totals

Eighteen notes, nineteen causes (PB8014 and PB8222 have two each; PB8236 and PB8238 share one). Seven causes are
caught at build, one of them in part. Two are caught by the subject test. Ten are not affected. By note: nine are
caught wholly or in part, and nine are not affected at all.

### 5.3 One more, found while measuring

`WRITE FILE F1 FROM 5` is refused with COBOL7352 citing `§2023:14.9.51.3 SR7 b), §2023:14.9.35.3 SR10 b)`. The second
is the rule of the REWRITE statement. `MoveBinder.BindFilePhraseRecord` writes both statements' citations in three
messages. It is the sibling of PB8139 in the same method and would fail the subject test. The program and output are
in `E:/COBOL-coord/scratch/fable-design/editions/NOTES.md`.

### 5.4 The case against

Half of the sample is untouched. The errors that remain are the ones that produce wrong refusals and illegal
acceptances; the errors that are removed produce a wrong sentence under a right refusal. A wrong sentence costs a
user less than a wrong verdict. The work is also large: 1,446 report sites in 245 files change, and every message
that gains its edition's words changes a test's expected output.

What answers it: the wording class is not small (242 note titles, and 53% of the catalog's commits), it recurs
because nothing checks it, and each new edition multiplies it. The first two steps cost a few days and stand alone.
The store is piloted on one subsystem before any other is converted, and §8 says what result of the pilot ends the
work there.

## 6. Target

### 6.1 Editions and texts

The editions are data: `rules/editions.json` lists `85`, `2002`, `2014`, `2023`, and for each the texts in force
(`85`: the 1985 standard and its 1989 and 1993 amendments). A citation names a text; a form names editions.
`EditionInfo.All` and every generator read the list.

### 6.2 The store

`rules/diagnostics/<CODE>.json`, one file per diagnostic code. It replaces the diagnostic's row under `WiseOwl.Cobol.Editions/Diagnostics/Rows/`
and the snapshot in `tests/doc-facts/diagnostics/`.

```json
{
  "code": "COBOL0718", "id": "turn-directive-malformed", "severity": "error",
  "title": "A TURN directive is not written as its format prints it.",
  "rules": [
    {
      "id": "name-repeated",
      "subject": "TURN directive",
      "forms": [
        { "form": "EachNameOnce", "editions": [2002, 2014],
          "words": "No exception-name shall be specified more than once in one TURN directive.",
          "cite": { "2002": "§2002:7.2.19.2 SR3", "2014": "§2014:7.3.20.2 SR3" } },
        { "form": "EachCombinationOnce", "editions": [2023],
          "words": "No exception-name-1 and file-name-1 combination shall be specified more than once in a TURN directive.",
          "cite": { "2023": "§2023:7.3.25.3 SR3" } }
      ],
      "absent": { "85": "COBOL-85 has no compiler directives." }
    }
  ]
}
```

Rules of the store:

- **Every edition of `editions.json` appears once in a rule**: in the `editions` of one form, or in `absent` with
  its reason.
- **`words` is a quotation** of at least four words, and the check finds it under `cite[e]` in the transcription of
  every `e` in the form's `editions`, with the engine of `scripts/spec/cite.py`. A form may give `words` per edition
  when the difference is typography or the number of an operand (`identifier-2` for `identifier-3`) and the
  requirement is the same; each is checked in its own edition.
- **`cite` has an entry for each edition of the form.** A tool (`rule_store.py --propose`) fills them from the
  same-words comparison that `iso_rule_chains.py` makes today, and from the 1985 lineage. The file holds the result,
  so a reader sees every citation and the product needs no chain.
- **`form`** is named only when a rule has forms that require different things. The names become an `enum`.
- **A form may carry data** that the condition reads (a list of classes, a limit). The generator gives that rule a
  form type of its own, derived from `RuleForm`, with the data as typed properties. The data sits beside the words it
  restates, in the same form.
- **`subject`** is the heading the rule stands under (a statement, a clause, a function, a directive), or `general`.
- A rule may take its forms from another rule (`"forms-of": "COBOL0844/operand-numeric"`), so a rule enforced under
  two codes is written once. A rule may list `see`, citations it mentions and does not enforce, in the same checked
  shape.
- A rule whose citation depends on a fact of the program gives the citation per value of a closed key. COBOL-85
  prints the rules of sequential, relative and indexed files in three modules, so `"cite": { "85": { "sequential":
  "§1985:VII.…", "relative": "§1985:VIII.…", "indexed": "§1985:IX.…" } }`, and the generated `At` takes the
  organization. This is what `EditionCite` does today.
- A diagnostic that enforces no rule of the standard (a limit of this compiler, an internal error, a repository
  condition) has `"rules": []` and keeps a free message.

### 6.3 The types (layer: `WiseOwl.Cobol.Editions`)

```csharp
/// <summary>A text of the standard that a citation can name.</summary>
public enum StandardText { Ansi1985, Amendment1989, Amendment1993, Iso2002, Iso2014, Iso2023 }

/// <summary>A citation of one unit of one text. Only generated code constructs one.</summary>
public readonly record struct ClauseRef
{
    internal ClauseRef(StandardText text, string locator, string? rule) { … }
    public override string ToString();          // "§2002:7.2.19.2 SR3"
}

/// <summary>What a rule requires in the editions that state it in the same words.</summary>
public sealed record RuleForm(string Words, ClauseRef Cite, ImmutableArray<ClauseRef> See);

/// <summary>A rule of the standard that one diagnostic enforces. Generated from the store.</summary>
public sealed class Rule
{
    public DiagnosticDescriptor Diagnostic { get; }
    public string Subject { get; }
    /// <summary>The rule as <paramref name="edition"/> states it; null when that edition does not state it.</summary>
    public RuleInForce? At(EditionInfo edition);
}

/// <summary>A rule whose forms require different things: the site decides by form.</summary>
public sealed class Rule<TForm> where TForm : struct, Enum
{
    public RuleInForce<TForm>? At(EditionInfo edition);
}

public readonly record struct RuleInForce(Rule Rule, RuleForm Form, EditionInfo Edition);
public readonly record struct RuleInForce<TForm>(Rule<TForm> Rule, TForm Which, RuleForm Form, EditionInfo Edition);
```

Generated, one member per rule: `Rules.TurnDirectiveMalformed.NameRepeated` is a `Rule<TurnNameRepeatedForm>`, and
`enum TurnNameRepeatedForm { EachNameOnce, EachCombinationOnce }`.

The sinks (`EditionContext` in the binder, `DiagnosticBag` in the front end, both behind `IDiagnosticSink`) gain

```csharp
void Refuse(RuleInForce rule, string finding);
void Refuse<TForm>(RuleInForce<TForm> rule, string finding) where TForm : struct, Enum;
```

and print `finding — ISO §…: "words"`, with `rule.Rule.Diagnostic` as the code. The severity is the descriptor's,
through `EditionSeverityPolicy`. `EditionDiagnostic` carries the rule id and the `ClauseRef` as fields, so a test
or a tool reads them without parsing the message. A descriptor with no rule is reported through an arm of its row
(`Error(DiagnosticArm, values)`, DESIGN-architecture-review section 8.3 (2)); the generator writes no arm for a descriptor that
has rules, so no site can report it but through its rule.

### 6.4 What a site looks like

```csharp
if (Rules.TurnDirectiveMalformed.NameRepeated.At(edition) is { } rule)
{
    bool repeated = rule.Which switch
    {
        TurnNameRepeatedForm.EachNameOnce        => !seenNames.Add(name),
        TurnNameRepeatedForm.EachCombinationOnce => !seenPairs.Add((name, file)),
    };
    if (repeated) diagnostics.Refuse(rule, $">>TURN: '{name}' is specified more than once");
}
```

`At` returning null covers COBOL-85. The `switch` has no default arm, so a third form (a 2027 rewording) is a build
error at this line (CS8509, an error in this solution). The site holds no year, no citation and no quotation.

### 6.5 The three registers and the word tables

| A difference in | Is stated as | Asked through |
|---|---|---|
| whether a construct exists, or is obsolete, archaic or removed | a construct row | `ConstructRegistry.Check`, in `VersionConformancePass` and the ledger sites |
| what a rule requires of the program | a rule entry with forms | `Rules.X.At(edition)` and `Refuse` |
| what a valid program does | a `DialectBehavior` row | `DialectBehaviors.IsActive`, in the binder, lowering and run time |
| whether a word is reserved, context-sensitive or free | a row of the word tables | `ReservedWords`, `ContextSensitiveWords` |
| a function or exception-name an edition has | that catalog's window | `EditionWindow.VerdictAt` |

Changes to the registers that stay:

- A construct row's `citation`, `rule1985`, `citation2002` and `citation2014` become one `cite` object of the store's
  shape, with `words` where the row quotes. `ConstructRegistry.Check` prints them through `ClauseRef`.
- A `DialectBehavior` row's two citation strings become `ClauseRef` values for each side of the change. The 36
  `IsActive` sites that guard a refusal become rule entries with two forms; a member with no site left is deleted.
- The word tables merge into one row per word with a standing per edition (`reserved`, `context-sensitive` with
  its context, `free`), so a word that changed standing is one row.
- A year comparison (`Year`, `DialectLevel`) outside `WiseOwl.Cobol.Editions` and generated code is an
  analyzer error (WOCA0010). The run time, which cannot reference `Editions`, compares a year in `DialectBehaviors` and `IsoCitations`
  alone. A named `bool` property of `EditionInfo` states a fact that is none of the rows above (`MaxDigits`), and, until the rule store
  has its entry, a rule that differs by edition.

### 6.6 Inventories

An inventory row's id and a `ClauseRef` are the same designation in two spellings (`SR-14.9.51.3-7` and
`§2023:14.9.51.3 SR7`; `scripts/spec/citation.py` converts). The store check therefore:

- requires that the row each `cite` names exists in that edition's inventory;
- writes, into each inventory row a form cites, the code and rule id that enforce it (replacing the free notes that
  name a code in 2,432 rows of 2023);
- compares the row's `editions` with the form's;
- lists every row marked `restricts: yes` that no rule entry, construct row or general format accounts for, per
  edition. The length of that list is a count of illegal source the compiler may accept, and it is compiler progress
  in the sense of `CLAUDE.md`.

### 6.7 The subject test

Each report made through `Refuse` records the rule's `subject` and the statement, clause, function or directive
in which the binder stood (`EditionContext.At` already has the parse context). One conformance test reads every
diagnostic that the suite's cases draw and fails when a rule whose subject is one statement was reported in another.
`general` subjects pass. This is a test of behaviour: it runs the compiler on programs and reads what it printed.

### 6.8 Messages, reference pages, the run time

- **Message**: assembled in the sink from the finding, the form's words and its citation. No site formats a
  citation.
- **Reference page**: `scripts/docs/ref_diagnostics.py` reads `rules/diagnostics/*.json` directly. The page lists,
  per rule and per edition, the words and the clause, and says where the rule is absent. `cobol --explain` prints
  the page as now.
- **Descriptors**: a source generator in the `WiseOwl.Cobol.Editions` build reads the store as additional files and
  emits `DiagnosticCatalog` and `Rules`. No generated C# is committed, so two branches that add diagnostics do not
  meet in one file.
- **Run time**: the generator emits, into `WiseOwl.Cobol.Runtime`, the rules whose entries are marked
  `"runtime": true`, in a type of the run time's own (the run time cannot reference `Editions`). A run-time message
  cites through it, in the edition of the element that is running.
- **Diagnostic codes**: none changes, none is retired, none is added by the migration. A code that serves several
  rules keeps serving them, and its page names each. Message text changes where the words become the edition's own;
  each such change is a correction and lands with its cases.

### 6.9 Layers and direction

`rules/` and the transcriptions → `rule_store.py --check` (the gate) and the source generator (the build) →
`WiseOwl.Cobol.Editions` (`ClauseRef`, `Rule`, `Rules`, `DiagnosticCatalog`, the registers) → front end → binder
and passes → lowering. The run time receives its generated subset and depends on nothing above it. No layer above
`Editions` constructs a `ClauseRef`.

### 6.10 What is deleted

The rows of `WiseOwl.Cobol.Editions/Diagnostics/Rows/`; the descriptor fields `IsoSection`, `Rule1985`, `No1985Rule`,
`Title1985`, `Title2002`, `Title2014`; the ten Cite-family methods and `Choose` over strings; `CitingInForce`,
`RuleChains.g.cs`, `RuleChains.Iso.g.cs` and the run time's `IsoCitations.g.cs`; `EditionRule` and `EditionCite`;
the seven description-technique properties of `EditionInfo` (they become seven rule entries); the per-edition slots
of `ArithmeticStatementRule`, `FromPhraseRules`, `IntrinsicCitations`, `BitAlignmentRule` and the private `Rule(…)`
helpers; `EditionCiteAnalyzer` and `EditionCiteSlotAnalyzer`; `tests/doc-facts/diagnostics/` and
`DiagnosticReferenceFactsTests`; `scripts/docs/ref_language_85.py`'s reading of `Rule1985`. `iso_rule_chains.py`
and `rule_chains.py` stay as the comparison behind `--propose`.

### 6.11 Earlier decisions

- `DESIGN-edition-framework.md`: **extended.** `EditionInfo`, `EditionWindow`, `EditionSeverityPolicy`,
  `IDiagnosticSink` and the generated `ConstructRegistry` stand as it describes them. This document adds the rule
  store beside the registry and gives the registry's citation columns a type.
- `DESIGN-version-conformance-pipeline.md`: §2.4.3 is **replaced in part.** A rule the program can break that
  differs by edition is a rule entry with forms, asked where the binder applies it. The behaviour register keeps the
  differences in what a valid program does. Its ban on an inline year stands and gains its analyzer. The rest of the
  document (superset parse, one gating pass, the ledger of §1.1) stands.
- `DESIGN-architecture-review.md`: the layer list stands; the diagnostic catalog stays in `editions`.
- `DESIGN-intrinsic-functions.md` §5.3: **fits, with one change.** `RuleRef` derives a function's clause from its
  place in the edition's order, so function rules need no store entry; `RuleRef.CiteAt` returns a `ClauseRef`, and a
  refusal of an argument goes through `Refuse` with a `RuleInForce` built from the `RuleRef` and the row's words.
  `AbsentBefore2023` is a year in a field name; it becomes the set of editions that print the rule, so that 2027 is a
  value and not a second field.
- `DESIGN-statement-interruption.md` §7.5: **unchanged.** Its edition differences are behaviours. A run-time message
  it produces cites through the run time's generated rules.

## 7. The hard cases

Citations in this section were checked with `scripts/spec/cite.py --check`.

**A rule in one edition only.** "A TURN directive shall not be specified within an exception processing PERFORM
statement" (§2023:7.3.25.3 SR5). One form with `editions: [2023]`; 2002 and 2014 in `absent` ("the edition has no
exception processing PERFORM statement"); 85 in `absent`. `At` is null below 2023 and the site does nothing there.

**A rule that moved, same words.** "If file-name-1 is specified, exception-name-1 shall begin with the COBOL
characters 'EC-I-O'" is §2002:7.2.19.2 SR5, §2014:7.3.20.2 SR5 and §2023:7.3.25.3 SR4. One form, three citations,
all proposed by the tool, each checked. The site is `Refuse(rule, finding)` and never names a number.

**Words changed, and the condition with them.** §2002:7.2.19.2 SR3 ("No exception-name shall be specified more than
once in one TURN directive") and SR4 ("No file-name shall be specified more than once for one exception condition")
become one rule in §2023:7.3.25.3 SR3 ("No exception-name-1 and file-name-1 combination shall be specified more than
once in a TURN directive"). §6.2 and §6.4 show it. A second example with COBOL-85: §2023:13.18.10.3 SR1 ("If integer-1
is specified, integer-2 shall be greater than integer-1"; the same words at §2002:13.16.10.2 SR1 and §2014:13.18.10.2
SR1) against §1985:VII.3.3.3 GR4, which says only that the integers "refer to the minimum and maximum size of the
physical record, respectively". Two forms, `Ordered` and `MinimumNotAboveMaximum`; the site's `switch` holds `<=` and
`<`. `DialectBehavior.BlockContainsRangeOrdered` is deleted.

**Severity changed.** CALL … ON OVERFLOW is archaic in 2002 and 2014 and removed in 2023. This is a construct, and its
row already says so (`call-on-overflow-removed-2023`): `EditionWindow` gives archaic, then removed, and
`EditionSeverityPolicy` gives a warning, then an error that `--permissive` makes a warning. The change here is that
the row's citations are checked values per edition instead of one sentence.

**A word reserved in some editions and context-sensitive in others.** MULTIPLE is reserved in COBOL-85 and is a
context-sensitive word of the LOCK ON phrase from 2002. Today it is a row in each of two tables. In the merged
table it is one row: `{ "word": "MULTIPLE", "85": "reserved", "2002": { "context": "LOCK ON phrase" }, "2014": …,
"2023": … }`. The lexer's word set and the user-word verdict read that row.

**A syntax error that must name only what the edition prints.** `CLOSE F1 WITH REWIND` at 2023 (PB7959). The words
offered come from the parser's expected set, filtered by `EditionPlace` through construct availability; that stays.
What changes is the citation: the description-technique rule ("the elements of a general format are written in the
sequence it prints them") is a rule entry with a form per numbering of clause 5, and the statement's general format
is a `see` reference taken from a generated table of format clauses per edition (the same-heading comparison of
`iso_rule_chains.py`). The message cannot cite the CLOSE format of another edition. `EditionPlace` itself is not
improved by this design.

**A rule whose operand comes from a later edition.** The operands of a range-expression "shall be of the same class
and shall not be of class boolean, object or pointer" at §2002:14.8.12.2 SR4 and §2014:14.9.12.2 SR4; §2023:14.9.13.3
SR4 adds message-tag. Two forms whose words differ and whose condition is the same test over a different set. The
entry gives the form a datum, `"excludes": ["boolean", "object", "pointer"]`, generated as a property of the form,
and the site tests the operand's class against `rule.Form.Excludes`. The message at 2002 cannot say message-tag,
because its words are the 2002 form's.

```csharp
if (Rules.EvaluateRangeOperands.Class.At(edition) is { } rule && rule.Form.Excludes.Contains(operandClass))
    ctx.Refuse(rule, $"EVALUATE {written}: the operand is of class {operandClass}");
```

**A run-time rule.** EC-DATA-OVERFLOW is in the list of COBOL-2014 (§2014:14.6.12.1.5 Table 14) and not in
COBOL-2002's. Whether the name may be written is the exception catalog's window (`EcInfo.IntroducedIn`, COBOL0878),
which stays. Whether the condition is raised is a behaviour, which stays. The message of the fatal condition cites
through a rule entry marked `runtime`, whose forms begin at 2014; at 2002 the run time's `At` is null, and the
behaviour row is what guarantees that the raise is not reached there. A test runs the program at each edition.

**A refusal that two rules justify.** A subscript in a VALUE clause that is a constant-name of the wrong kind breaks
"subscript-1 and subscript-2 shall be integer numeric literals" (§2023:13.18.63.3 SR19) read with the rule that lets a
constant-name stand for a literal (§2023:13.10.3 SR2). The entry's form cites SR19 and lists SR2 under `see`. Both
are checked values in every edition of the form. The rule broken is one; the other is context.

**A rule for which the implementor chose.** A CODE-SET with no representation on the medium this compiler provides is
a processor-dependent element. The entry carries `"annex": "A3"` (today's `DeclinedAnnex`), and its forms cite the
item of the edition's own annex. Where the standard leaves the choice to the implementor, the entry names the row of
`conformance-register.json` that records the choice, and the reference page prints it. The posture (warn for A.3,
refuse for A.4) stays a function of the annex, as `DiagnosticDescriptor.PostureClause` has it.

**A permissive relaxation.** `--permissive` changes a severity and nothing else: `EditionSeverityPolicy` is the one
place. A rule entry may say `"permissive": "warning"`; the default is that a rule is an error on both axes. A vendor
extension is a row of `NonstandardExtension` with its own diagnostic (COBOL2894 under `--flag-extensions`), and a
rule entry never encodes one: a form's words are the standard's or the check fails.

**COBOL 2027.** Add `2027` and its text to `editions.json`, and the transcription to `specs/`. Then:

1. `rule_store.py --propose 2027` adds 2027, with its citation, to every form whose words the 2027 text prints under
   the same subject. The same pass does the construct rows' citations and the format table.
2. `rule_store.py --check` fails for every rule in which 2027 is in no form and not in `absent`, every construct row
   whose citation has no 2027 entry, and every word row with no 2027 standing. That output is the work list.
3. A reworded rule gets a new form. If the form is named, its `enum` gains a member, and each site that switches on
   it stops building until it decides.
4. The 2027 inventory lists its restricting rules that nothing accounts for (§6.6): the new rules.
5. `EditionInfo.Validate` reads the list. No call gains an argument, because no call has a slot per edition.

## 8. Migration

Each step lands alone. A step is behaviour-neutral unless it names what it fixes.

| # | Step | Proof | Size | Model |
|---|---|---|---|---|
| 1 | **Citation agreement check.** `audit_code_citations.py` gains the comparison of `harvest.py`: a Cite-family call whose 2002 or 2014 slot differs from the same-words chain, and a 2023 rule whose sites disagree, fail unless listed with a reason. Adjudicate the 26 present cases; fix D1 (§5.3) | the check; a case for each citation corrected | 3 files, 250 lines, plus the fixes | Sonnet |
| 2 | **No year comparison outside `Editions`.** Done: `EditionComparisonAnalyzer`, and each site a construct question, a behaviour or a named property | the solution builds with the analyzer at error; the conformance suite unchanged | 60 files, 600 lines | Opus |
| 3 | **The store, the generator, the types, `Refuse`, and a pilot.** The preprocessor and compiler directives (45 report sites, with every hard case of the TURN directive). Messages keep their present text through a `text` field per form that the pilot allows in place of `words` | the pilot's cases unchanged; unit tests of the generator against invalid entries; `rule_store.py --check` in the gate | 40 files, 2,500 lines | Opus |
| 4 | **Register citations.** Construct rows and `DialectBehavior` rows cite through the store's shape. Fixes PB787 | `VersionMatrixTests`; the COBOL0900 messages compared before and after by script | 350 row files by tool, 10 source files, 400 lines | Sonnet |
| 5 | **Convert the sites, citations first**, one chunk per area: data description; file and report; procedure statements (two chunks); object orientation and repository; intrinsic functions; parser and syntax errors. A tool writes entries from the existing tuples; each site becomes `Refuse`. `text` keeps the message | expected output of the suite unchanged; the `§` analyzer at error for the converted projects' directories | about 1,400 sites, 245 files, seven chunks of about 3,000 lines | Sonnet, Opus for entries with several forms |
| 6 | **Words from the texts.** Per area, `text` is replaced by checked `words`. Each message whose words were another edition's is a defect, filed and fixed in the chunk | `rule_store.py --check`; the cases whose expected text changes are read, each against its citation | seven chunks, each about 200 entries and their cases | Opus |
| 7 | **Pages and descriptors from the store; deletions of §6.10** | `ref_diagnostics.py --check`; the reference pages compared before and after | 30 files, minus about 22,000 lines | Sonnet |
| 8 | **Inventory cross-check and the subject test** (§6.6, §6.7). Fixes PB870's class and finds the siblings of PB8139 | the two checks | 8 files, 800 lines | Opus |
| 9 | **One word table.** | the generated lexer word set and `ReservedWords` verdicts identical for every word and edition, by a script | 12 files, 600 lines | Sonnet |

Order: 1, 2, 3, 4, then 5 and 6 area by area, 8 after the first two areas, 7 when the last area is converted, 9 at
any time after 3.

**The smallest prefix worth doing alone is steps 1 and 2.** They need no new type, and they find citation
disagreements now and make the year-comparison rule real.

**Where to stop.** After step 3 if the pilot shows what §9.2 lists. After step 5 the citations are data, checked in
every edition, and the rewriter is gone; that is a stable state, and step 6 can then be paid for by area according
to how many defects each area yields.

## 9. Risks, and what would show the design wrong

### 9.1 Risks

- **Expected-output churn.** Step 6 changes message text in many cases. It is done by area, and each change is read
  against its citation, which is the work that finds the defects; but it is slow.
- **Quotation as a requirement.** Some rules are long, and a rule may be enforced in part. A form quotes the part it
  enforces; the check needs four words under the cited unit. A requirement that is the sum of two sentences has two
  `words`.
- **The store becomes a second language.** It is kept to the fields of §6.2. Anything that needs a conditional is
  code at the site, over a named form.
- **Shared helpers.** A helper that reports for several statements takes the `Rule` from its caller. A wrong
  argument is still possible; the subject test is the net.
- **Findings that speak of the edition.** A finding can still say something untrue of an edition ("takes 0..1
  arguments", PB8222). The finding is code and is not checked.
- **Two homes during migration.** Between steps 3 and 7 a converted area uses the store and an unconverted one uses
  `Cite`. The `§` analyzer is on per directory, so the boundary is visible in the build.

### 9.2 Evidence that would show it wrong

- In the pilot, more than about one site in seven needs an escape: a citation or words computed from the program in
  a way a closed key cannot express.
- In the pilot or the first area, the forms whose words differ (367 slots at 2002, 278 at 2014) turn out to be
  rewordings with no difference in requirement in nearly every case. Then step 6 is copying, and the work should stop
  at step 5.
- Entries per site stay near one, and entries reused by several sites stay rare. Then the store is the same text in
  another file, and only its checks have value; keep the checks and consider generating the entries from annotated
  sites instead.
- Notes of this class arrive at the same rate in a converted area as before.
- A 2027 draft, tried through `--propose`, leaves most rules undecided because the edition renumbers and rewords
  throughout. Then the same-words comparison needs a weaker match, with review, and the claim of §1 item 6 is weaker.

## 10. Not checked

- The 24 rules whose sites disagree on a counterpart were read in the list, not adjudicated or probed one by one.
- The classification of §2.2 by script ends a statement at the first `;`. The hand sample is 47 sites of 1,446.
- §2.4 counts rules from citations in the statement of the site. Citations built in helpers are not counted.
- The count of 465 notes in §2.6 is a search of titles.
- No conformance suite or solution build was run. The only compiler runs are the two probes in the notes file.
- The size estimates of §8 are from the counts of §2, not from a trial conversion. The pilot is the first trial.
- Whether an expected-output file of the conformance suite matches message text exactly, and so how much step 6
  changes, was not measured.
- The 1989 and 1993 amendments were considered only as texts of edition 85; no rule of either was worked through.
- The run time's `run-time-citation-arms.json` and the 2002 and 2014 inventories' open rows were not read.
