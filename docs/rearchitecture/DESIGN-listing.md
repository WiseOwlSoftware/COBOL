# DESIGN - the source listing

> **Status: IMPLEMENTED (kb/Work PB5925 is the decision record). Section 11 lists its limits.**
> The listing is backend-neutral (no C#: section 6.9 reads the assembly and its PDB), and it is built from the source plus the
> symbol table (section 4.1; `SymbolTable` is the one store of names, section 6.7.1).
> Inputs: `E:/COBOL-coord/scratch/my-20261115/listing-survey/listing-requirements.md` (every listing rule of every
> edition) and `survey.md` (competitors).

## 1. Purpose

The owner decision: "Our compiler should have the best listing." 1985 requires a listing; 2002, 2014 and
2023 leave it to the implementor. This design builds ONE listing model from the compiler's own data and renders it three
ways: a paginated text listing for people and printers, a hyperlinked HTML page, and a versioned JSON document with a
published schema.

The bar is IBM Enterprise COBOL's listing in every section, plus what no competitor has (survey.md section 10):

| Section | IBM Enterprise COBOL 6.x | This design |
|---|---|---|
| Source | SOURCE, NUMBER, COPY text | Every physical line of every file in inclusion order, with file and line, COPY depth, the REPLACE and REPLACING results shown at the line they changed, conditionally omitted lines marked, debugging lines marked |
| Diagnostics | FLAG, inline and at the end | Inline at the line and column, summary at the end, each citing the rule of the edition in force; listing line and file line both shown |
| Options | Options in effect | Every option, its value and whether it is the default; compiler, runtime and .NET versions; edition |
| Data map | MAP: offsets, lengths, nested-program map | Every item including INDEXED BY indexes, constants and condition-names: level, offset, length, usage, picture, OCCURS/ODO, REDEFINES/RENAMES, and the .NET field or type the item became |
| Cross-reference | XREF: defined and referenced lines | Every use classified defined / read / written / modified, for data, procedures, files, programs and copy members; the PERFORM and CALL graph |
| Verb counts and statistics | VBREF, statistics | Verb counts with every line, lines by kind and by file, diagnostics by severity |
| Object code | LIST / OFFSET (assembler) | Each COBOL statement's method and IL offset range, read from the produced assembly and its portable PDB, and (on request) its IL: the same for any backend |
| Machine-readable | SYSADATA (binary records; the text listing "is not a programming interface") | Versioned JSON with a generated schema: the stable programming interface |
| Standard hooks | EJECT, SKIP, TITLE; others not found | '/' and '*', DATE-COMPILED, `>>LISTING`, `>>PAGE`, `>>DISPLAY` UPON LISTING, COPY SUPPRESS, the effect of logical conversion: all of them |

## 2. Requirements, edition by edition

### 2.1 1985 (required)

| # | Rule | Citation | How this design meets it |
|---|---|---|---|
| 85-1 | "each compiler accepts source programs written in reference format and produces an output listing of the source program in reference format" | §1985:IV.7.1 | On by default at `--std 85` (section 8); every physical line listed as written |
| 85-2 | "The meaning of lines and character positions is defined by the implementor" | §1985:IV.7.1 | A line is a physical line of the file; the medium is a file; page length and width are options (section 7.1) |
| 85-3 | "The slant in the indicator area causes page ejection prior to printing the comment line in the listing of the source program"; a '*' line prints "at the next available line position in the listing" | §1985:IV.7.2.4 | `ListingLine.PageBreakBefore` for a listed '/' line (section 4.5); '*' lines print in sequence |
| 85-4 | "The entries on the output listing need be indented only if the input is indented" | §1985:IV.7.4 | The text of each line is the physical text, so indentation is as written |
| 85-5 | the program-name "identifies the source program, the object program, and all listings pertaining to a particular program" | §1985:VI.3.3.4 GR1 | Every page heading names the program containing its first line; the program map lists every program (sections 6.1, 6.5) |
| 85-6 | the same for nested programs | §1985:X.3.1.4 GR1 | The heading names the innermost program; the program map shows the nesting |
| 85-7 | DATE-COMPILED "provides the compilation date in the Identification Division source program listing"; the paragraph "is replaced during compilation with a paragraph of the form" `DATE-COMPILED. current date.` | §1985:VI.3.4.1, §1985:VI.3.4.4 GR1 | The listing prints the paragraph as `DATE-COMPILED. <compilation timestamp>.` in place of the comment-entry (section 6.2) |
| 85-8 | DATE-COMPILED is obsolete but required: obsolete elements "in the Identification Division have been placed in the obsolete element category"; "A conforming implementation of Standard COBOL is required to support obsolete language elements" | §1985:C.1, §1985:I.1.5.2.3 | As 85-7 |
| 85-9 | WHEN-COMPILED: the "compilation date and time if provided in the listing of the source program" denote the same time as the returned value | §1989:A.2.46.3 RV3 | One compilation timestamp (section 5) |
| 85-10 | "An implementation must accept the syntax and provide the function for all Standard COBOL language elements" | §1985:I.1.5.2.2 | The '/' line and DATE-COMPILED have their function |

### 2.2 2002, 2014, 2023 (implementor-defined; every rule applies once a listing is produced)

| # | Rule | 2002 | 2014 | 2023 | How this design meets it |
|---|---|---|---|---|---|
| L-1 | Listings outside the standard's scope: "The form and content of listings produced during compilation, if any"; so are "The form or content of error, flagging, or warning messages" (the same text in all three editions) | §2002:1 | §2014:1 | §2023:1 | The form is ours; this document is its definition |
| L-2 | "Whether the compiler produces a source listing is implementor defined" | §2002:7.2.15.2 GR1 | §2014:7.3.16.2 GR1 | §2023:7.3.18.3 GR1 | Produced on request (`--listing`); documented in DOC-A.1-117 |
| L-3 | Annex item: "Listings (whether and when produced by the compiler, effect of logical conversion). This item is required" (2002 item 90, 2014 item 106, 2023 item 117) | §2002:B.1 | §2014:A.1 | §2023:A.1 | DOC-A.1-117 |
| L-4 | Logical conversion: "The implementor shall define the effect on the source listing, if any, of logical conversion" | §2002:6.4 | §2014:6.5 | §2023:6.5 | The listing shows the physical lines (before conversion); continuation lines are listed as written; DOC-A.1-117 says so |
| L-5 | Stage: "The implementor defines the stage during which actions associated with listings, if any, take place"; the annex item of the stage (2002 item 165, 2014 item 182, 2023 item 200) "is conditioned on the implementor producing listings" | §2002:7, §2002:B.1 | §2014:7.1, §2014:A.1 | §2023:7.1, §2023:A.1 | The text-manipulation stage records the actions; the listing applies them after compilation (section 4.4); DOC-A.1-200 |
| L-6 | Comment lines: '/' "causes page ejection followed by printing of the comment line"; '*' at the next line position | §2002:6.2.6.1 | §2014:6.3.6.1 | §2023:6.3.7.2 | As 85-3 |
| L-7 | COPY SUPPRESS: library text not listed; "If a listing is being produced, the COPY statement itself is listed" | §2002:7.1.2.3 GR4 | §2014:7.2.2.3 GR4 | §2023:7.2.3.4 GR4 | `ListingInclusion.Suppress`; the visibility pass (section 4.5) |
| L-8 | After COPY, "the LISTING directive that is in effect for the COPY statement itself is considered to be in effect" | §2002:7.1.2.3 GR5 | §2014:7.2.2.3 GR5 | §2023:7.2.3.4 GR5 | The visibility pass restores the state at the end of each inclusion |
| L-9 | The NOTE: "It is recommended that the implementor provide a listing of the original compilation group" (2023: "The implementor can provide a listing of the original compilation group") | §2002:7.2.15 | §2014:7.3.16 | §2023:7.3.18.1 | The source section IS the original compilation group; the manipulated text is shown as annotations |
| L-10 | "The default LISTING directive is '>>LISTING ON'" | §2002:7.2.15.2 GR2 | §2014:7.3.16.2 GR2 | §2023:7.3.18.3 GR2 | Visibility starts ON |
| L-11 | "Each LISTING directive shall be listed, even if the listing is being suppressed by a LISTING directive" (the same text in all three editions) | §2002:7.2.15.2 GR3 | §2014:7.3.16.2 GR3 | §2023:7.3.18.3 GR3 | A LISTING directive line is always listed |
| L-12 | OFF: "source lines shall not be listed until a LISTING directive specifying or implying the ON phrase is encountered"; ON: "source lines shall be listed until either a LISTING OFF directive is encountered" or the end | §2002:7.2.15.2 GR4, GR5 | §2014:7.3.16.2 GR4, GR5 | §2023:7.3.18.3 GR4, GR5 | The visibility pass |
| L-13 | "a PAGE directive shall cause page ejection followed by listing of the PAGE directive" | §2002:7.2.16.3 GR2 | §2014:7.3.17.3 GR2 | §2023:7.3.19.4 GR2 | `PageBreakBefore` on a listed PAGE line |
| L-14 | "If a source listing is not being produced, a PAGE directive shall have no effect" | §2002:7.2.16.3 GR3 | §2014:7.3.17.3 GR3 | §2023:7.3.19.4 GR3 | No listing: the PAGE event is recorded only into `TextStageTrace.None`, which drops it |
| L-15 | DISPLAY directive (2023 only): operands transferred "to the source listing or compile-time-device-1 or both"; "Any conversion of data required is defined by the implementor"; with a listing, "the data transfer shall take place irrespective of whether it is suppressed by the LISTING directive"; UPON LISTING: "data is transferred to the same device as that used for source listings"; no UPON: "the default is as if UPON LISTING were specified" | | | §2023:7.3.12.4 GR1, GR2, GR5a, GR6 | A `ListingDisplay` at the directive's place, always listed; to standard output when no listing is produced |
| L-16 | WHEN-COMPILED: the same time as "the compilation date and time if provided in the listing" | §2002:15.80.2 RV3 | §2014:15.92.2 RV3 | §2023:15.99.3 RV3 | One compilation timestamp (section 5) |
| L-17 | The warning mechanism: "An implementation shall provide a warning mechanism that optionally may be invoked by the user at compile time" | | | §2023:4.2.10 | Not a listing rule; its warnings (COBOL2894) are diagnostics and appear inline |

**The inventory rows these rules are.** 2002 has fifteen listing rows, every one CONFORMS: `2002-FMT-7.2.15.1`,
`2002-FMT-7.2.16.1` (the LISTING and PAGE formats), `2002-GR-7.1.2.3-4`, `-5`, `2002-GR-7.2.15.2-1` to `-5`,
`2002-GR-7.2.16.3-1` to `-3`, `2002-RV-15.80.2-3`, `2002-DOC-B.1-90` and `2002-DOC-B.1-165`, witnessed by `Listing2002Tests`
and the suite. 2014's rows (`2014-FMT-7.3.16.1`, `2014-FMT-7.3.17.1`, `2014-GR-7.2.2.3-4`, `-5`, `2014-GR-7.3.16.2-1` to `-5`,
`2014-GR-7.3.17.3-2`, `-3`, `2014-RV-15.92.2-3`, `2014-DOC-A.1-106`, `2014-DOC-A.1-182`) are witnessed by
`Listing2014Tests` and the suite. The behaviour needs no edition-specific
code: the trace and visibility rules are edition-neutral, and both editions' rules are the 2023 sentences (each checked in its own
text; 2002 and 2014 have no PUSH, POP or DISPLAY directive and no exception-checking PERFORM).

2002 removed DATE-COMPILED ("AUTHOR, INSTALLATION, DATE-WRITTEN, DATE-COMPILED, and SECURITY paragraphs", §2002:F.1), so
its replacement happens at `--std 85` only; at a later edition the paragraph is already refused (COBOL0902) unless
`--permissive`, where it is replaced as at 85.

### 2.3 What the standard leaves to us, decided here

- The medium: a file per format beside the assembly (section 8).
- When: at `--std 85` by default; at 2002, 2014 and 2023 on request.
- Copied library text IS listed (1985 is silent; the later editions list it unless SUPPRESS).
- Stage (L-5): LISTING, PAGE and COPY SUPPRESS act during text manipulation, recorded by the text stages and applied
  when the listing is built.
- `>>PAGE` under `>>LISTING OFF`: GR4 stops the listing of "source lines", and a PAGE directive line is a source line
  that GR3 does not exempt, so it is neither listed nor ejects a page. A '/' line under OFF likewise.

## 3. What the compiler knows, and where

The structures each part of the listing reads.

| Fact | Where it lives |
|---|---|
| The physical text of every file read, tabs expanded | `ReferenceFormatMap.PhysicalText` (src/WiseOwl.Cobol.Frontend/Preprocessor/ReferenceFormatMap.cs), one map per file in `CopyProcessor.ReferenceFormats`, each pass's maps returned by `TextStages.Run` |
| Fixed or free form of each physical line | `ReferenceFormatMap.AreaAt`, `ReferenceFormatMap.Create` (format changes by line) |
| The indicator area of a fixed-form line | `FixedFormLine.Indicator` (src/WiseOwl.Cobol.Frontend/Preprocessor/FixedFormLine.cs): `internal`, THE one reader of fixed-form columns, and the front end grants `InternalsVisibleTo` to two test assemblies only (`WiseOwl.Cobol.Tests.Unit`, and `WiseOwl.Cobol.Tests.Conformance` for the parse oracle's observer), so the Compiler cannot read it |
| The kind of each physical line | `ReferenceFormatMap.KindAt`, a public `PhysicalLineKind` recorded where the conversion decides it (`FixedFormConverter.KindOf`, `FreeFormConverter.Convert`); section 4.4.1 |
| Resultant line to physical file, line and column | `SourceLineMap.Origin`, `SourceLineMap.Locate`, `LineOrigin.Spans`, `OriginSpan.Layout` (src/WiseOwl.Cobol.Frontend/Common/SourceLineMap.cs); `FrontendResult.LineMap` |
| Lines a false `>>IF`/`>>WHEN` branch omitted | `LineOrigin.Omitted`, `SourceLineMap.IsOmitted`, marked in `TextManipulationRun.Render` |
| COPY expansion, its depth, the copybook found, the lines it occupies | `CopyProcessor.ExpandCopiesOneLevel` (the `expandCopybook` callback gets the depth and the resultant line piece where the copybook begins), `CopyProcessor.ResolveOneCopy` (`OneCopyResult`: outcome, path, the library text as written, the REPLACING operands), `CopyProcessor.ParseCopyStatement` (reads SUPPRESS); each inclusion is recorded in `TextStageTrace`, section 4.4 |
| COPY text-names and library-names | `CopyNameUse`, `FrontendResult.CopyNames` |
| REPLACE and COPY REPLACING | `ReplaceStatementProcessor.ApplyReplaceStatements`, `ReplacingMatcher.ApplyReplacements` |
| `>>LISTING`, `>>PAGE` | The `LISTING` and `PAGE` arms of `TextManipulationRun.Render`; the driver holds the LISTING state, carried for PUSH / POP; section 4.4 |
| `>>DISPLAY` | `DisplayDirective.ApplyDisplay` and `DisplayDestinations`: LISTING maps to `CompileOutputStream.Listing`, which `ApplyDisplay` sends into the trace when a listing is produced |
| Front-end diagnostics | `Diagnostic(Code, Severity, Message, Location, Span)` (src/WiseOwl.Cobol.Frontend/Diagnostics/Diagnostic.cs), structured, physical `SourceLocation` |
| Bind diagnostics | `EditionContext.Records` holds each as a `Diagnostic`, and `CompilerDriver.Result.Diagnostics` is the result's one list; section 6.3 |
| Edition citation in a message | `EditionInfo.Cite` (src/WiseOwl.Cobol.Editions/EditionInfo.cs), chooses the edition's text when the message is built |
| Program units | `BoundUnit.Name`, `ExternalizedName`, `ClassName`, `Parent`, `Children`, `Initial`, `Common`, `Recursive`, `IsFunction`, `IsPrototype`, `SourcePosition` (src/WiseOwl.Cobol.Model/Binding/Bound/BoundUnit.cs); only after a successful bind |
| Data items | `DataItem.Level`, `CobolName`, `ClrName`, `StructName`, `Pic`, `PictureText`, `Occurs`, `OccursSpec`, `RedefinesTarget`, `Renames`, `Storage` (`StorageForm`: `NativeInt`, `NativeFloat`, `CharImage`, ...), `DeclaredAt`, `Indexes`, `Own88s`; roots in `DataBindResult.Forest` (`ForestSlice.Roots`) |
| Offsets and lengths | `RecordLayout.OffsetInRootWithEveryIndexOne`, `RecordLayout.FirstOccurrenceOffsetOf`, `RecordLayout.OccupiedBytes`, `ItemLength.Positions` |
| Every declared name, its attributes and its occurrences | The symbol table (`SymbolTable`, section 6.7.1), read as its finished snapshot. The bound tree is not the source of the occurrences: a `Place` carries no source position, and a written name reaches its symbol along many paths (section 6.7.2) |
| Statement position | `BoundStatement.At` (a resultant `DiagnosticCursor`, stamped by `StatementBinder.BindStatement`) |
| The object code | The back end behind the `CodeGenBackend` seam (C# through Roslyn, or CIL) writes the assembly and `<out>.pdb` with one sequence point per COBOL statement at `BoundStatement.Span`. The listing reads no back end's internals: it reads the produced assembly and its portable PDB (section 6.9) |
| The compile timestamp | `CompilationInputs.CompileClock` (the clock seam), read through `CompilationInputs.ReadCompilationTime` (section 5), which `ProgramEmitter._whenCompiledStamp` calls lazily for WHEN-COMPILED's constant; `CompilationInputs.ReadsCompilationTime` records that the output depends on it. CURRENT-DATE reads the run-time clock (`WiseOwl.Cobol.Runtime.IO.Clock`), not the compile timestamp |
| The CLI | `Program.BuildParser` (System.CommandLine options), `CliOptions`, `Program.RunCompile`; the library entry `CompilerDriver.Compile(CompilerDriver.Options)` returns `CompilerDriver.Result` on every outcome |

## 4. The ONE listing model

### 4.1 Shape: the listing is the SOURCE plus the SYMBOL TABLE

The owner decision: "Listing should I think be created from symbol tables plus source code." The listing model has
TWO primary inputs, and every section is a view of them:

1. **The source, with its provenance**: every physical line of every file read, each line's kind
   (`ReferenceFormatMap.KindAt`, section 4.4.1), and the text stages' trace of COPY, REPLACE, conditional compilation,
   LISTING and PAGE (`TextStageTrace`, section 4.4). It exists as soon as the source is read.
2. **The symbol table**: the ONE store of the program's names (`SymbolTable`, section 6.7.1). Each entry is one
   declared name with the attributes the listing needs (for a data item: level, picture, usage, offset, length,
   OCCURS/ODO, REDEFINES, the native field and its .NET type; for a program: its attributes and its .NET type; ...)
   and every OCCURRENCE of the name (position, length, use: defined, read, written or modified, and its statement).
   The binder writes it as it declares and resolves; the listing reads only the FINISHED table, never a binder,
   emitter or Roslyn type.

Two kinds of fact are PLACED on the source by their source position, not inputs of their own: the diagnostics of every
phase, and the object-code map read from the assembly's PDB (section 6.9). The options and the compilation timestamp
are the header.

| Section | View of |
|---|---|
| Source (with inline diagnostics, DISPLAY lines) | the source; diagnostics placed by position |
| Data map, file map | the symbol table's data, index, condition, constant and file entries (attributes) |
| Cross-reference | the symbol table's entries and their occurrences |
| Program map | the symbol table's program entries, joined to the source's program ranges |
| Statistics and verb counts | the source (lines, verbs) and the cross-reference (counts of names and uses, when the listing holds it) |
| Object-code map | the PDB's sequence points, placed by source position |
| Options, header | the compilation's options and timestamp |

```
 SOURCE (text stages, Phase 0-1)                 SYMBOL TABLE (Bind)                 PLACED BY POSITION
   ReferenceFormatMap per file: text, kinds        SymbolTable entries                  diagnostics (every phase)
   SourceLineMap: resultant -> physical              attributes (written where the       object-code map (assembly +
   TextStageTrace: inclusions, replacements,          binder decides them)                 PDB, after the backend)
     LISTING, PAGE, DISPLAY                          occurrences (written by Identify)
   SourceUnitFacts: program ranges, verbs,
     DATE-COMPILED
                \______________________________________|_____________________________________/
                                                      v
                       ListingBuilder (WiseOwl.Cobol.Compiler/Listing): ListingLineIndex places every position,
                       ListingVisibility decides printed lines and page breaks, one builder per section (a view)
                                                      v
                                ListingDocument (WiseOwl.Cobol.Listing, immutable)
                                 /                    |                    \
                     TextListingRenderer     HtmlListingRenderer     JsonListingWriter
```

**One index places every position.** Every fact that has a position has it in RESULTANT space: a token's line, a
symbol-table occurrence's position, `BoundStatement.At`, `EditionContext.Cursor`. The listing turns a resultant
position into a listing line through ONE index, `ListingLineIndex`, built once from the line map and the inclusion
trace; a sequence point's physical position goes through the same index. A new section is placed by construction,
never by a second mapping (rule 5). The model itself stores listing line numbers and physical `(file, line, column)`
coordinates, never a resultant position.

### 4.2 The assembly: `WiseOwl.Cobol.Listing`

The model and the three renderers live in their own project, `src/WiseOwl.Cobol.Listing`, which references NO project of
the solution. A renderer therefore cannot reach a binder, parser or emitter type: "renderers read only the model" is
enforced by the compiler, and the project is its own lowest layer. The layers are by NAMESPACE, so the builder in the Compiler cannot share
the model's namespace: the model and renderers are `WiseOwl.Cobol.Listing` and `WiseOwl.Cobol.Listing.Text` (layer
`listing`), the builder is `WiseOwl.Cobol.Compiler.Listing` (layer `compiler.listing`, which may use `listing`, the front
end's `frontend.pipeline`, `frontend.preprocessor` and `frontend.common`, and `editions`). The builder names no type of the
composition root: the driver hands `ListingFacts` plain values (the source path, the output path, the `EditionInfo`, the
compile-clock delegate) and maps its own `Outcome` to `ListingOutcome`, so no edge runs from `compiler.listing` up to
`compiler.pipeline`. The Compiler references it and fills the model. A tool written in .NET can
reference the same assembly to read the JSON into the same types.

The model's root (all types are immutable `sealed record`s with `IReadOnlyList` members):

```csharp
namespace WiseOwl.Cobol.Listing;

public sealed record ListingDocument(
    ListingHeader Header,                         // compiler version, edition, timestamp, main source, outcome, parse, back end
    IReadOnlyList<ListingFile> Files,             // every file read: id, path, role (source | library), SHA-256
    IReadOnlyList<ListingInclusion> Inclusions,   // every COPY, in text order, with parent, depth, outcome, SUPPRESS
    IReadOnlyList<ListingLine> Lines,             // the source section, in listing order
    IReadOnlyList<ListingProgram> Programs,       // every program, function, class, method; nesting; line ranges
    IReadOnlyList<ListingDiagnostic> Diagnostics, // in listing order
    IReadOnlyList<ListingFlaggedConstruct> FlaggedConstructs, // the edition flags' constructs, by edition, kind and construct
    IReadOnlyList<ListingDisplay> Displays,       // >>DISPLAY UPON LISTING transfers
    IReadOnlyList<ListingOption> Options,
    ListingStatistics? Statistics,                // null when not requested
    ListingDataMap? DataMap,                      // null when not requested or not producible
    ListingCrossReference? CrossReference,
    ListingObjectCodeMap? ObjectCode,             // from the assembly and its PDB (section 6.9)
    IReadOnlyList<ListingSectionStatus> Sections); // each requested section: produced, or why not

public sealed record ListingLine(
    int Number,                 // the listing line number, 1-based, unique in the document
    int File, int FileLine,     // ListingFile id and the 1-based physical line in it
    int? Inclusion,             // ListingInclusion id; null for the main source
    int Depth,                  // inclusion depth, 0 for the main source
    ListingLineForm Form,       // Fixed | Free
    ListingLineKind Kind,       // the front end's PhysicalLineKind (section 4.4.1), mapped
    string Text,                // the physical text as the file holds it, tabs expanded (ReferenceFormatMap.PhysicalText)
    bool Omitted,               // a false >>IF / >>WHEN branch omitted it (LineOrigin.Omitted)
    bool Listed,                // the visibility pass's answer (section 4.5): the text and HTML renderers print it
    bool PageBreakBefore,       // the visibility pass's answer: '/' comment, >>PAGE, new outermost program
    int? Program,               // ListingProgram id of the innermost program containing the line
    ListingReplacement Replacement, // WHICH replacement: None | DateCompiled (the paragraph's first line, printed
                                //   in place of Text, marked 'E') | DateCompiledEntry (a further line of its comment-entry,
                                //   replaced with it and not printed) | Replacing (REPLACE or COPY REPLACING
                                //   matched text beginning on the line: printed as written, marked 'R', with 'R' rows UNDER
                                //   it). The kinds render differently, so the kind is data.
    string? Replaced,           // what the compiler compiled in place of Text, when different: DATE-COMPILED's
                                //   replacement, or every resultant line the index places on the line, joined by
                                //   LF (empty when the replacement removed what the line held)
    IReadOnlyList<int> Diagnostics,  // ListingDiagnostic ids anchored on this line
    ListingMargin? Margin,      // the embedded margin, computed ONCE by the builder (section 6.2): a definition line's
                                //   offset, length and usage, or a statement line's defining listing lines
    IReadOnlyList<ListingNameUse> Names, // each name occurrence on the line: (Column, Length, Symbol, Use), the text
                                //   margin's and the HTML links' one input
    IReadOnlyList<ListingSpan> Spans, // what the compiler read each stretch of Text as: (Column, Length, Class),
                                //   made once by SyntaxSpanBuilder (section 7.2); the HTML colours by it, the text ignores it
    int? SpaceBefore,           // the blank rows a SKIP line asked for before the line
    string? Title);             // the title a TITLE line gave the pages from this line on
```

`ListingMargin` and `ListingNameUse` are joins of the data map and the cross-reference onto lines. They are made ONCE,
by `LineAnnotationBuilder` in the Compiler, and stored on the line; the text renderer prints `Margin` and the HTML
renderer turns each `ListingNameUse` into a link. No renderer joins two sections (PB5925 decision 1), so the text and
the HTML cannot disagree about a line. `PhysicalLineKind` is the front end's public enum: the Listing assembly
references nothing, so the model declares its own `ListingLineKind` and the builder maps one to
the other in one `switch`, `ListingLineKinds.Of`. `ListingLineKind` has every member of `PhysicalLineKind` but
`CommentEntryCandidate`, which the builder settles from the parse before it maps (section 4.4.1).

Every other record (`ListingInclusion`, `ListingProgram`, `ListingDiagnostic`, `ListingDataItem`, `ListingSymbol`,
`ListingReference`, `ListingObjectRange`, ...) refers to lines by `Number` and to files by id. Section 6 defines each.

**What a request changes is what the document HOLDS, never what is computed.** `Sections` has one status per
section ASKED FOR, in the order of the one enum `ListingSection`; a section not asked for has no status and its part of the
document is empty: `Lines` and `Displays` are the source section's, `Diagnostics` (and each line's `Diagnostics`) the
diagnostics section's, `Options` the options section's (an empty list), `Statistics` the statistics section's (null). The
header, `Files`, `Inclusions` and `Programs` are always held: every line, inclusion and diagnostic refers to them, and every
page heading names a program (§1985:VI.3.3.4 GR1), so the `programs` section decides whether the program MAP is printed, not
whether the units exist. The builder places, decides and counts every line whatever was asked for, since the program
ranges, the diagnostics' placement and the statistics stand on them; so the statistics of a listing without its source
section count every line, and those of one without its diagnostics section count every diagnostic.

`ListingRequest` (also in this assembly) is the input: `OutputBase` (a path without
extension, null for the default, or `-` for no file), `PageLength`, `PageWidth`, `Formats` and `Sections`. Each of its rules is one
function (`PageLengthProblem`, `PageWidthProblem`, `FormatsProblem`, `SectionsProblem`) that the command line calls and the
request itself asks, in its constructor and in each `init` accessor, so neither an object initializer nor a `with` expression can
build a request the listing would fail. `FormatsProblem` judges the output base and the formats together (at least one format;
exactly one when `OutputBase` is `-`, since two would interleave in one stream), so those two have no `init` accessor of their
own: `WithDestination` changes both.

`Sections` is no flags enum: the JSON contract refuses a flags enum in the model (`ListingJson`'s converter, a value
is one member's name), and a second enum of sections for the request would be a second list of them. It is
`ListingSectionSet`, a value set over the one enum `ListingSection`, so `ListingSectionSet.All` holds every member of the
enum; `ListingSectionSet.Standard` is section 8's default. ONE table, `ListingSections`, holds each section's command-line word and
parses a list (`Spelling`, `Spellings`, `TryParse`, `StandardSpelling`, `AllSpelling`); `ListingSectionSet.ToString` spells a
set back through it. `Sections` is an init property beside the positional ones, `Standard` unless set.

ONE table, `ListingOutput`, holds each format's
command-line spelling, file extension and renderer (`Spelling`, `Extension`, `Write`, `TryParse`, `Each`); the listing's
exit writes files through it and the command line prints `-` through it, and `ListingOutputTests` calls every switch for
every member of `ListingFormats` (`Text`, `Json`, `Html`).
The document's schema identity is two properties of `ListingDocument` itself, `Schema` (JSON `$schema`, the constant
`ListingDocument.SchemaUrn`) and `SchemaVersion` (the constant `ListingDocument.CurrentSchemaVersion`), init properties
beside the positional ones so a reader sees the version the file was WRITTEN at, not this compiler's. `CompilerDriver.Options.Listing` is a
`ListingRequest?`; null means no listing and no listing work (section 9).

`ListingOutput.Write(format, document, request, Stream)` WRITES a format to a stream as it is rendered, in
`ListingOutput.Utf8` (UTF-8, no byte order mark), and the stream is
flushed and left open for its owner. A format is never held whole: the listing's exit (`ListingWriter`) opens each file as a
`FileStream`. Holding a format whole costs three times its size
(the buffer, the string copied from it, the encoding of the string), and an `all` listing is several times the source's size
(section 9). The table's one switch dispatches every format to its renderer: the text and HTML renderers write
characters to a `TextWriter` (a `StreamWriter` the table makes over the stream), the JSON writer serializes bytes to the stream itself.
The table's second entry, `ListingOutput.Write(format, document, request, TextWriter)`,
writes a format as CHARACTERS, streamed the same way: the text and HTML renderers write to the writer directly, and the JSON
serializer's bytes are decoded into it as they arrive (a private write-only stream with a UTF-8 decoder, so no format is held
whole there either). The `Stream` entry is a format's file; the `TextWriter` entry is the command line's `-`, which writes through
the process's standard output writer (section 8). `ListingOutputTests.EveryFormat_WrittenAsCharacters_IsWhatItsFileHolds` ties them.
A test reads a format as text through the same one call (`tests/_shared/ListingRendering.cs`).

### 4.3 Who fills what, at which stage

| Part | Filled from | Stage | Producible when |
|---|---|---|---|
| `Files` (path, role, SHA-256) | the source path and each inclusion's file; the digest recorded by `CompilationInputs.ReadSourceText` when `CompilationInputs.DigestsFiles` is set, which only a listing compilation sets | Text stages | The source was read |
| `Lines` (text, form, kind) | `ReferenceFormatMap.PhysicalText`, `ReferenceFormatMap.AreaAt` and `ReferenceFormatMap.KindAt` (section 4.4.1) of every file of the listed pass (section 4.4) | Text stages (Phase 0) | The source was read |
| `Inclusions`, `Line.Inclusion`, `Line.Depth` | `TextStageTrace` inclusion events | Text stages | The source was read |
| `Line.Omitted` | `SourceLineMap.IsOmitted` | Text stages | The source was read |
| `Line.Replaced` (REPLACE) | `TextStageTrace` replacement events | Text stages | The source was read |
| `Line.Listed`, `PageBreakBefore` | `ListingVisibility` over the directive events and inclusions | Listing build | Always |
| `Programs` (names, nesting, ranges), DATE-COMPILED, verb counts | `SourceUnitFacts`, read off the parse tree the parser built, recovered or not | Parse (Phase 1) | The text stages finished |
| `Programs` (attributes, the .NET type) | the symbol table's program entries: `ListingProgram.Attributes`, joined by `DataMapBuilder.ProgramAttributesOf` through the program entry's position | Bind | The bind finished with no error |
| `Diagnostics` | `CompilerDriver.Result.Diagnostics`: the front end's `Diagnostic`s, the binder's records (`EditionContext.Records`), each expansion's own compilation's records moved to its EXPANDS entry, and the backend's, which the seam reports as the same `Diagnostic` (section 6.3) | Every phase | Always (what was reported) |
| `Displays` | `TextStageTrace`'s DISPLAY transfers (section 4.4) | Text stages | The source was read |
| `DataMap` | the symbol table snapshot's entries and their attributes (section 6.6), by `DataMapBuilder`; the margin by `LineAnnotationBuilder` | Bind | The bind finished with no error: a refused program's sizes are not a compiled program's, so the section says `the bind refused the program` (`the source was not parsed` after a front-end error) |
| `CrossReference`, `Line.Names`, `Line.Margin` | the symbol table snapshot's entries and occurrences (section 6.7.1) | Bind | The bind finished with no error, as for the data map |
| `ObjectCode` | the produced assembly and its portable PDB, read with `System.Reflection.Metadata` (section 6.9); deposited by the driver as plain paths (`ListingFacts.DepositObjectCode`) once the backend wrote them, and read only when `object-map` or `object-code` is asked for (`ListingFacts.ReadsObjectCode`) | After the backend | An assembly was written: otherwise the section says `check-only compile: no code generated`, `the source was not parsed`, `the bind refused the program`, `the selected back end does not compile the program`, `the backend produced no assembly` or `the assembly was not written`, and `the backend wrote no PDB` for an assembly written without one |
| `Options`, `Header` | `CompilerDriver.Options`, the compilation timestamp; the options rows are built by `OptionsSectionBuilder` in the composition root and deposited as plain values (`ListingFacts.Options`, section 6.4) | Driver | Always |
| `Statistics` | the finished lines, the diagnostics, the programs and `SourceUnitFacts.Statements` (`StatisticsSectionBuilder`, section 6.8) | Listing build | The source was read; the verbs once it was parsed |

A listing is produced on EVERY outcome once the source text was read: frontend error, bind error, backend error and
success. A section that cannot be built at the outcome reached is not omitted silently: its `ListingSectionStatus` says
it was not produced and why (for example `DataMap`: "the bind refused the program"). This matters
most when the compile fails, which is when a listing is most read.

### 4.4 Provenance through COPY, REPLACE and conditional compilation: `TextStageTrace`

The text stages run several times per compilation (the §2023:14.9.28.4 GR14 fixed point and the comment-entry fixed point
in `FrontendDriver.Parse` and `TextStages.Run`). The trace follows the discipline the per-pass `DiagnosticBag` already
follows: one `TextStageTrace` per pass, created in `TextStages.Run` beside `passDiagnostics`, handed to
`CopyProcessor` and to `TextManipulationRun`. When no listing is requested the front end passes
`TextStageTrace.None`, whose methods do nothing.

**Which pass is listed.** The listing takes EVERY fact from ONE pass, the pass whose diagnostics are the compilation's:
the settled pass, whether its parse succeeds or fails, and when no pass settles the FIRST failing pass
(`ImplicitOpFixedPoint.Run`'s `firstFailure`). Each pass is
built as one `FrontendResult` (its `LineMap`, `Directives`, `Areas`, `CopyNames` and its `ListedPass`: `TextStageTrace`, format
maps (`ReferenceFormatMap` per file), `SourceUnitFacts`, resultant text and text classes), the `firstFailure` pair holds that
pass's diagnostics and result, and `FrontendDriver.Parse` returns the one record from every exit. So the
line index, the inclusion ranges and the anchored diagnostics always describe one resultant frame. A test covers the
failed case: a `>>SOURCE FORMAT` in an exception-checking PERFORM's WHEN phrase plus a syntax error after END-PERFORM,
and the listing anchors each syntax error on the line `diagnostics` names. The test (`ListingOutcomeTests.AFailedParse_ListsThePassWhoseDiagnosticsAreReported`)
checks the pass itself: the lines between the directive and END-PERFORM are listed as free form and every other line as fixed
(§2023:14.9.28.4 GR14 restores the format immediately before END-PERFORM), and the line the reported error names is a
listed line holding the offending word. The same test asserts the anchoring: the
error naming the offending word is placed on its line at its column, and every reported error at the line and column its record
names.

Facts, each recorded at the one place the stage acts:

| Fact | Recorded in | Carries |
|---|---|---|
| An inclusion (`TextInclusion`) | `CopyProcessor.ExpandCopiesOneLevel`, which brackets the expansion (`TextStageTrace.BeginInclusion` before it hands the library text on, `EndInclusion` after, so a COPY met inside is a child) from `ResolveOneCopy`'s result (`OneCopyResult` carries the outcome, the path, the text-name and the library-name), and `TextManipulationRun.RenderCopybook` (`PlaceInclusion`: the output-frame range it renders into), carried to the resultant frame by `TextManipulationDriver.Manipulate` through `ReplaceStatementProcessor.ReplaceLineMap` (`ToResultantFrame`) | id, parent id, depth, the COPY statement's first and last origin, text-name, library-name, the file read (or none), the outcome, SUPPRESS, the RESULTANT line range the library text occupies in the final frame |
| A replaced line (`TextReplacedLine`) | `ReplacingMatcher.ApplyReplacements` (COPY REPLACING) and `ReplaceStatementProcessor.ApplyReplaceStatements` (REPLACE) | the physical line the matched text begins on and the inclusion that holds it |
| A change of the LISTING state (`TextListingSwitch`) | `TextManipulationRun`, emitting branch only | the cause, ON or OFF, the inclusion and the line |
| A PAGE directive (`TextDirectiveSite`) | `TextManipulationRun.Render`, emitting branch only | the inclusion and the line |
| A DISPLAY transfer to the listing (`TextDisplayTransfer`) | `DisplayDirective.ApplyDisplay` | the inclusion, the directive's line and the text |

- **The LISTING state has ONE holder, the conditional-compilation driver, and the trace records its CHANGES.** The LISTING
  directive is not the only thing that changes it. The end of library text restores the state (§2023:7.2.3.4 GR5), and two more
  changes no pass over physical lines can see: a PUSH saves
  and a POP restores it (the LISTING directive is pushable, §2023:7.3.22.4 GR2 saves every directive "other than EVALUATE, IF,
  PAGE, POP, or PUSH"), and the implicit PUSH ALL / POP ALL of an exception-checking PERFORM (§2023:14.9.28.4 GR14) restore it
  at END-PERFORM. Deciding GR5 in the listing would be a second implementation of a rule the driver must apply anyway
  (a PUSH after the COPY saves the restored state). So `TextManipulationRun` holds `_listingOn` (ON by default,
  §2023:7.3.18.3 GR2), carried by its `DirectiveStateStack` (`DirectiveStateRegistry`'s LISTING row names the driver) and
  restored in `RenderCopybook` at the end of each library text, and records every change as a `TextListingSwitch(Cause, On,
  Inclusion, Line)`: `Directive` (the directive's physical line in its inclusion; the line itself is always listed, GR3),
  `Pop` (a written POP's line), `ImplicitPop` (the END PERFORM phrase's RESULTANT line, the op's own line) and `InclusionEnd`
  (the inclusion that ended). The trailing implicit ops, keyed after the last encounter, are applied at the end of the source
  text when a listing records, since the lines after them are listed by the state they restore. A LISTING directive changes
  state a PUSH saves only while a listing is produced (GR1), so `StateEncounter.ChangesState` is set for it only then:
  a compilation without a listing re-runs no text stage for it.
- **GR5 reads the state at a library text's START and END, so those are encounters too.** The driver
  applies an implicit op lazily, immediately before the encounter it is keyed to, which is exact for every state a directive
  reads. GR5 is the one reader that is not a directive: `RenderCopybook` takes "the LISTING directive that is in effect for
  the COPY statement itself" at the COPY and puts it back at the end of the library text. Keyed to directives alone, the
  POP ALL before an END-PERFORM written between the last directive and a COPY would act only at the first directive INSIDE the
  library text, after the state at the COPY was taken, and the end of the library text would put back the stale OFF, hiding
  every line after the COPY. So while a listing records, each library text's first line and the line after its last are
  `StateEncounter`s (`ChangesState` false; `MeetLibraryTextBoundary`), the ops key to them like to a directive
  (`KeyImplicitOps`, by resultant line: the COPY expansion begins and ends a line, so no op shares an encounter's line), and
  an op inside the library text after its last directive acts before GR5 restores. Without a listing nothing reads the
  LISTING state (GR1), so no boundary is recorded.
- **Every fact carries the inclusion OPEN when the stage met it** (`TextStageTrace.Current`): a directive, a DISPLAY transfer,
  a PAGE directive, and a COPY REPLACING match (made in `RenderCopybook` once the lines of the library text are selected, while its
  inclusion is open: `TextStageTrace.ReplacedByCopy`). A line a false path omits is therefore never a changed line, and it
  keeps its own line inside a match, so it is still marked omitted. A nested inclusion recorded before the replacement moves
  with its text (`MoveNestedInclusions`). A copybook copied twice therefore places each fact in its own block. A
  REPLACE match is made after every inclusion closed, so it is recorded by the merged driver's output line
  (`ApplyReplaceStatements` reports each match's offset to an observer only a listing passes) and carried to the resultant
  frame by `ToResultantFrame` with the inclusion ranges; the listing places it through `ListingLineIndex.Of(int, SourceOrigin)`.
- **The 'R' rows are the resultant text, placed by the one index.** The listing shows the text the compiler COMPILED from the
  line, which the resultant text holds
  (`FrontendResult.Listed.ResultantText`, the listed pass's text, beside its `LineMap`). `DirectiveEffectsBuilder.MarkReplaced` gives each
  changed line every resultant line the index places on it, so a replacement that spans lines or joins them is shown whole.
- **SUPPRESS** is parsed by `ParseCopyStatement` and recorded on the inclusion (`TextInclusion.Suppress`, `ListingInclusion.Suppress`).
- **DISPLAY** (the paragraph below): the decision "into the listing or to an output
  stream" is made once, in `ApplyDisplay`: a `Listing` destination goes into the trace (`TextStageTrace.Display`, with the
  inclusion and the directive's physical line) when the trace records, and is a `CompileOutputStream.Listing` transfer on the
  bag otherwise, which the CLI writes to standard output. So a compilation with a listing transfers no `Listing` line at all,
  and the placement needs the inclusion, which an origin alone does not name.
- **Placement.** `DirectiveEffectsBuilder` (Compiler, `Listing/`) is the one placement of these facts: each becomes a listing
  line through `ListingLineIndex`, a fact no listing line holds throws (an unresolvable input fails loudly), and
  `DirectiveEffects` (the state from each listing line on, the LISTING directive lines, the PAGE lines, the suppressed lines) is
  what `ListingVisibility` reads.

The inclusion's RESULTANT range is what makes a copybook copied twice two blocks of listing lines with a right answer
for "which one": `ListingLineIndex` maps a resultant line to the innermost inclusion whose range holds it, then the
line's origin (`SourceLineMap.Origin`) to the physical line within that inclusion. The merged driver already places a
directive met inside library text in the final frame (`_renderBase + output.Count`); the inclusion range
uses the same arithmetic. A test checks it: a copybook copied twice with different REPLACING operands, a diagnostic in the
second copy, and the listing anchors the diagnostic in the second block.

Listing order: the main source's physical lines in order; after the last physical line of a COPY statement, that
inclusion's lines (recursively), each at `Depth + 1`. An inclusion that found no library text (`NotFound`, `Circular`)
lists no lines; its diagnostic is anchored on the COPY statement. When the compilation joins several source files, each
further file follows the one before it at depth 0 (`TextInclusion.IsSource`) under a `SOURCE <path>` row
(`TextListingRenderer.SourceHeading`).

`DISPLAY` transfers: `DisplayDestinations` returns `CompileOutputStream.Listing` for LISTING and
for no UPON phrase (GR6). When the compilation produces a listing, the transfer is recorded into the trace at its directive
and the builder places it as a `ListingDisplay`; when it
does not, the CLI writes `Listing` lines to standard output exactly as `Standard` lines are written, which is the documented
no-listing behaviour of DOC-A.1-53/54 and §2023:7.3.12.4 GR2's implementor-defined case.

#### 4.4.1 The kind of each physical line: `PhysicalLineKind` and `ReferenceFormatMap.KindAt`

The Compiler cannot read `FixedFormLine` (internal; the front end grants `InternalsVisibleTo` to two test assemblies
only, `WiseOwl.Cobol.Tests.Unit` and `WiseOwl.Cobol.Tests.Conformance`), and must not: `FixedFormLine` is THE one reader of fixed-form
columns, and a second reader of position 7 in the listing would misplace the indicator of a line whose
sequence area holds a supplementary-plane character. The boundary is therefore a public RESULT, not public access to
the reader. The normalizer classifies every line it converts and keeps the answer:

- `src/WiseOwl.Cobol.Frontend/Preprocessor/PhysicalLineKind.cs` (public):
  `enum PhysicalLineKind { Source, Comment, PageEjectComment, DebuggingLine, Continuation, Directive, CommentEntry,
  CommentEntryCandidate, CcvsExcluded, NotAnIndicator, Blank, CompilerOptions, ListingControl }`. It is the one classification:
  `FixedFormConverter.KindOf` returns it, `Comment` for '*' and `PageEjectComment` for '/'.
- Recorded where the decision is made, with no new reading of any column: `FixedFormConverter.ConvertLine` (the
  indicator kind, `CommentEntry` while `_inCommentEntry`, `CommentEntryCandidate` for a carried candidate,
  `Directive` for a `>>` line, `Blank`), `FreeFormConverter.Convert` (free form: `Source`, `Comment` for a `*>` line,
  `DebuggingLine` for `>>D`, `Directive`, `CommentEntry`, `Blank`) and `LogicalLineConverter.NormalizeToFreeFormMapped`
  (a discarded `>>SOURCE` line is `Directive`). The classifiers record the INDICATOR's answer, and the
  shared `LogicalLineBuilder` refines a line where IT decides it, through its one `Classify`: `Blank` (no program text),
  `Comment` (the floating comment indicator, where the edition reads it) and `Directive` (its `IsDirectiveLine`, where the
  edition has compiler directives). At `--std 85` a `>>` line is text, never `Directive`.
- `CompilerOptions` is a CBL or PROCESS line (`CompilerOptionLines`), taken out of the text before the conversion.
  `ListingControl` is an EJECT, SKIP or TITLE line. The conversion cannot tell it from a program's own word, so the parse
  decides it (`ListingControlLines`, in the token stream, after COPY), and the builder sets the kind from
  `SourceUnitFacts`.
- `ReferenceFormatMap.KindAt(int line)` (public) answers it. Copybooks
  pass through the same `NormalizeToFreeFormMapped`, so every file read gets its kinds with no second path.
- A `CommentEntryCandidate` (a COBOL-85 paragraph the conversion could not place, decided after COPY by
  `CommentEntryResolver.Resolve`) is settled by the builder from `SourceUnitFacts`: lines inside a comment-entry
  paragraph the parse read are `CommentEntry`, the rest `Source`.
- For fixed and free lines alike, each recorded kind equals the classification `FixedFormLine.Indicator` gives, so the
  recorded kind and the one reader agree.
- The kinds travel in a `PhysicalLineRecord` (one per text the conversion reads), in which,
  only when a listing is produced (`NormalizeToFreeFormMapped`'s `recordsDiscarded`), the conversion records where it DISCARDED a
  line's program text as an inline comment (§2023:6.5 GR3, at the one place the literal-aware scan stops on a comment indicator) or as
  the comment-entry of the paragraph the line heads (`CommentEntryStart`, the one reading of where it begins); `ReferenceFormatMap.DiscardedAt`
  answers it, and
  `ReferenceFormatMap.RegionsAt` answers where a fixed-form line's areas begin and end, read by `FixedFormLine`, the one reader of
  its columns. Section 7.2 colours by both: discarded text never reaches the lexer. A CARRIED candidate's header line (its division
  decided after COPY and REPLACE) is recorded too, when the conversion carries it, as where its comment-entry begins SHOULD it head
  a comment-entry paragraph: the builder reads it only of a candidate the parse settled as a header (`LineDraft.HeadsCarriedCommentEntry`,
  per listed copy of the line), so a carried header colours its entry as an immediate one does.
- A physical line is what the line-entry stage says (DOC-A.1-156: a text with n LINE FEEDs has n + 1 lines), so a
  file that ends in a LINE FEED lists an empty last line, as its reference-format map holds it.

### 4.5 Visibility and page breaks: `ListingVisibility`

One pass in the builder, over `Lines` in listing order, owns every rule that decides whether a line is printed and
whether a page starts before it. Renderers never re-decide it.

- State starts ON (§2023:7.3.18.3 GR2).
- A LISTING directive line is `Listed = true` whatever the state (GR3), then sets the state (GR4, GR5).
- Any other line: `Listed = state`. An `Omitted` line is still listed (it is source text; the marker says it was not
  compiled), as IBM's CONDCOMP(NOSKIPSRC) does.
- At an inclusion: if `Suppress`, every line of it (and of inclusions nested in it) is `Listed = false`; the COPY
  statement's own lines are listed by the ordinary rule (§2023:7.2.3.4 GR4). At the end of every inclusion, suppressed or
  not, the state returns to the state at its COPY statement (GR5).
- The pass DECIDES none of the state: it replays `DirectiveEffects.States`, the driver's own state at each change
  (a LISTING directive, a POP, an implicit POP ALL, the end of an inclusion, section 4.4), applying the changes that govern
  from one listing line in the order the driver made them. A line of `Suppress` library text is not listed even when it is a
  LISTING directive: §2023:7.3.18.3 GR3's exception names suppression "by a LISTING directive", and §2023:7.2.3.4 GR4 says the
  library text "is not listed". A POP line under OFF is a source line and is not listed; the state it restores governs the
  lines after it.
- `PageBreakBefore = true` for a listed line of kind `PageEjectComment` (§1985:IV.7.2.4, §2023:6.3.7.2), a listed
  PAGE directive line (§2023:7.3.19.4 GR2), and the first line of each outermost program after the first. An
  outermost program's listing range begins right after the previous one's last line (the first at line 1, the last ends
  at the last line), so the comment lines before an IDENTIFICATION DIVISION header are on the page of the program they
  introduce (`ProgramRangeBuilder`).
- A `ListingControl` line that is `Listed` acts and is not printed (`ListingLinePrinting.ActedOn`): EJECT and TITLE set
  `PageBreakBefore` of the next printed line, SKIP1 to SKIP3 its `SpaceBefore`, and TITLE its `Title`, which the
  page heading carries from that page on (`PageComposer`). One that is not `Listed` does nothing.
- At `--std 85` no directive exists, so every line is listed and only '/', EJECT and TITLE lines and program starts break pages.
- Whether the source section PRINTS a line is one answer, `ListingLine.Printing` (`ListingLinePrinting`:
  `Printed`, `NotListed`, `ReplacedWithDateCompiled`, `ActedOn`), derived in the model from the facts the builder records, `Kind`, `Listed`
  (this pass) and `Replacement` (a further comment-entry line of a replaced DATE-COMPILED paragraph,
  `SourceSectionBuilder.ReplaceDateCompiled`). The text renderer's source rows, the HTML renderer's `HiddenReason` and the
  statistics' `Unlisted` count read it and nothing else; it is not written to the JSON listing (`[JsonIgnore]`), so a reader of a
  JSON listing derives the same answer from the same written facts. `Unlisted` counts every line that is not `Printed`
  ("not listed" is what the reader of the source section sees missing, so a further DATE-COMPILED
  comment-entry line counts with the suppressed lines, and the count agrees with the source section).

### 4.6 The builder

`ListingBuilder.Build(ListingFacts facts, ListingOutcome outcome, string? backend)` in `src/WiseOwl.Cobol.Compiler/Listing/` is the one
constructor of a `ListingDocument`. `ListingFacts` is what the driver gathered at the outcome reached (the request; the frontend's
maps, trace and unit facts; the diagnostics; the finished symbol table or null; the path of the produced assembly and
its PDB or null; the options; the timestamp). Each section has one builder class (`SourceSectionBuilder`, `DataMapBuilder`, `CrossReferenceBuilder`,
`ObjectCodeMapBuilder`, ...) that reads only `ListingFacts` and `ListingLineIndex`; no builder class is a god class and no two
build one fact.

The driver has ONE exit for the listing, which does not depend on how many return points the compilation has:
`CompilerDriver.Compile` is a wrapper over the body (`CompileCore`, every return point of the compilation).
The body takes a `ListingFacts` collector and DEPOSITS each fact as its phase finishes: the front end's
listed pass (after `FrontendDriver.Parse`), the diagnostics (once, from `Result.Diagnostics`, which every return carries), the finished
symbol table (after `CompilationGroupBinder.Bind`), the assembly and PDB paths (after `backend.Emit`). The wrapper, when `Options.Listing` is set, builds and writes
the listing from whatever the collector holds and returns the result with `Result.Listing` set and the listing files
added to `Result.OutputFiles`.

What is listed is decided by the collector's STATE, never by which return was taken:
- no source text deposited (the refusals before the source is read, among them `SourceNotFound` and the `OutputNotWritable` of
  a path with no directory): no listing;
- source deposited: a listing, each section present or not produced with the reason. So a front-end
  error lists source and diagnostics; a bind error adds the program names from the parse; `CheckOnly` (a library caller
  may ask for both) has no object-code map ("check-only compile: no code generated"); an expansion's failure and a
  backend error have the symbol-table sections and no object-code map; a host that refuses the assembly write gets the
  listing written if its own path is writable, and each listing file the host refuses to write adds one error to
  `Result.Diagnostics` (`Diagnostic.OfTheHost`), the other formats still written. A compilation that had succeeded
  is then `OutputNotWritable` (exit status 73, as for a refused assembly: a listing is an output the user asked for), and any
  other outcome stays what it was; the header of a listing names the outcome of the compilation it lists.

A return point added to the body later needs no listing code. The no-listing path is the body alone, with a null
collector. `Compile` builds the facts, runs `CompileCore`, returns at once when no source text was deposited
(`ListingFacts.Frontend` is null), and otherwise asks `ListingWriter.Write` for a `ListingWritten(Document, Files, Errors)`,
which it folds into the result. `ListingWriter.Write` renders each requested format through
`ListingOutput` (`Each`, `Extension`, `Write`) into `BASE` plus that format's extension; `Files` lists each file written
and `Errors` holds one error per file the host refused, the other formats being written all the same (witness
`ListingJsonTests.ARefusedJsonFile_IsOneError_AndTheTextIsStillWritten`); a missing
directory of the listing's path, a place the user named (`--listing-output`) or the default beside the assembly, is no refusal:
`ListingWriter.Write` makes it, as the backend does for the assembly, so a compilation that fails before the backend still
lists its source (witnesses `ListingOutcomeTests.AListingInADirectoryThatIsNotThere_IsWritten` and
`AFailedCompilation_ListsBesideAnAssemblyInADirectoryItNeverMade`); a listing whose path is that of a file the compilation reads, or of
another output, refuses the whole compilation before anything is written (`CompilationFiles`, witness `OutputOverInputTests`); with `OutputBase` `-` both lists are empty and
the caller prints the one format; the driver maps its `Outcome` to `ListingOutcome` (`ListingOutcomeOf`). The front end is
built by the one `CompilerDriver.NewFrontend`, which the no-work drift test reads. Each kind of
outcome is a test (section 10 item 8): `Listing1985Tests.AFailedCompilation_StillListsItsSource` (front-end error, bind
error, no source) and `ListingOutcomeTests` (check-only, the refused assembly write of the last return, an output refused
before the source is read, a refused listing write, the listed pass of a failed parse), each asserting the outcome the
header names and the `ListingSectionStatus` of every section. A backend error has no source that reaches it (it is Roslyn
refusing generated C#, a compiler defect), so its witness is the outcome map: `ListingOutcomeMapTests` holds
`ListingOutcomeOf` total, every outcome that read the source mapping to the listing outcome of its own name.

## 5. The single compilation timestamp

The listing heading, DATE-COMPILED's replacement and WHEN-COMPILED denote one instant (§1989:A.2.46.3 RV3,
§2023:15.99.3 RV3). `CompilationInputs` owns the instant: `ReadCompilationTime` captures the clock on its FIRST call and
returns the captured value on every later call of the same compilation, recording it in
`CompilationInputs.CompilationTime` beside `ReadsCompilationTime`. The emitter (`ProgramEmitter`'s
`_whenCompiledStamp`) and the listing builder both call it, so whichever runs first captures and the other
reads the same instant. `CompilationInputs.CompileClock` is the one clock seam (tests set it).

Formats: WHEN-COMPILED keeps its §2023:15.99 21-character form (`DateTimeFunctions.Format21`). The listing heading and the
DATE-COMPILED replacement print the same instant as ISO 8601 local time with offset, `YYYY-MM-DD hh:mm:ss -05:00`;
`DATE-COMPILED. YYYY-MM-DD hh:mm:ss -05:00.` (the "current date" form is the implementor's). A compilation that asks for
a listing reads the clock even when the program has no WHEN-COMPILED, so `ReadsCompilationTime` is true for it: the
listing is output, and its content depends on the time.

## 6. Section content

### 6.1 Page heading and identification

Each page: line 1 `Wise Owl COBOL <version>  <edition name> (--std <year>)  <program-name>  <timestamp>  PAGE <n>`;
line 2 the section title and, in the source section, the main source path; a blank line. The program-name is that of
the innermost program containing the page's first listed source line (§1985:VI.3.3.4 GR1, §1985:X.3.1.4 GR1); outside
the source section it is the first outermost program. A compilation group of several outermost programs starts each on
a new page.

Line 1 never exceeds the page width, and when it does not fit, the fields YIELD in a fixed order:
the compiler's version first, cut at its end (a release build's version is `30.0.0+` and a 40-character commit, so its
build metadata goes first), then the edition, cut at its end, then the program-name, cut at its end. The instant and the
page number never yield: with their separators they take at most 40 columns, and the narrowest page is 100. So the two
facts the 1985 heading exists to carry, the program-name and the instant, are whole at every width for every name of 60
characters or fewer, which covers every `--std 85` name (30 characters at most) and every 63-character name at the default
width; only a longer name (a literal program-name of a later edition) on a narrow page is cut, after everything else has
yielded. One function composes the line (`TextListingRenderer.IdentificationLine`, the page number included). Line 2 keeps
the END of a source path that does not fit (the file's name), behind `...`.

The header also carries `Parse` (`ListingParse`: `NotParsed`, `Parsed`, `Recovered`), what the parse
made of the source. The front end decides it once, on the pass the listing is of: `Recovered` is its own verdict that the parse
did not read the source cleanly (`LexAndParse`'s `parsed` is false: a syntax error or an embedded block), carried as
`SourceUnitFacts.Recovered`; `ListingBuilder.ParseOf` only maps it. Everything read off the parse tree (the program map,
section 6.5, and the statistics' programs, statements and verbs, section 6.8) is read off a recovered tree too, and the
recovery may skip source, so after a recovery those parts hold only what it kept; each says so (below), from this one fact.

The header also carries `Backend` (JSON `backend`, HTML the "Back end" term): the back end that produced or refused the
assembly (`csharp`, `srm` or `cecil`, by the spelling `--backend` uses), from `CompilerDriver.Result.Backend`. It is null,
and absent from the JSON, when the compilation stopped before a back end ran. The text listing names the back end in the
options section's `--backend` row (section 6.4).

### 6.2 Source

One row per listed line, at the default width 132:

```
cols 1-6    listing line number
col  8      inclusion depth (blank at 0, 1-9, '+' beyond)
col  9      marker: '/' page-eject comment, '*' comment, 'D' debugging line, 'X' omitted by conditional compilation,
            'R' changed by REPLACE or REPLACING, 'E' DATE-COMPILED replaced, '>' directive, '-' continuation
cols 11-16  the physical line number in its file, right-aligned, printed only where it is not the listing number
            (`TextListingRenderer.FileLineColumn`): blank before a program's first inclusion, where the
            two are the same number, and on every later line of the source and every line of a library text, where
            they differ, the line in the file the programmer edits
cols 18-97  the line as written: a fixed-form line's 80 positions (sequence 1-6, indicator 7, area A 8-11, area B 12-72,
            identification 73-80); a free-form line's text, wrapped at col 97 onto rows marked '+'
cols 100-132 the embedded margin: the line's `ListingLine.Margin`, printed as the builder computed it (on a data
            definition line its offset, length and usage; on a statement line the listing line numbers where the names
            it uses are defined), present when the data map or the cross-reference was requested
```

A ruler (`----+----1----+----2 ...`) under each page heading marks the source columns. Each inclusion opens with a
banner row naming the text-name, library, the file read and the depth (`COPY PAYREC OF LIB1 -> lib/PAYREC.cpy (depth 1)`),
and a row `R` under each line REPLACE changed prints the compiled text. The banner is text in the source
columns like any line, so a banner longer than 80 positions (a long path) wraps onto `+` rows as a long line does: no row
of a page is wider than the page. A DATE-COMPILED paragraph prints its replacement
in place of its first line, marked 'E', and its comment-entry continuation lines are not printed (the paragraph "is
replaced"); the JSON keeps the written text. A line REPLACE or COPY REPLACING changed is printed as written, marked
'R', and under it each line of its compiled text in a row with 'R' in column 9 and the text in the source columns
(`TextListingRenderer.ReplacedRows`); a caret still stands under such a line, since the row shows it as written. A DISPLAY
directive's transfer prints after its directive's rows, or where they would stand when the line is not listed
(`TextListingRenderer.DisplayRows`, section 6.10).

### 6.3 Diagnostics

Inline: under the line a diagnostic is anchored on, a row `==> severity CODE (col n): message`, with a caret under the
column when the line is printed in full. Summary at the end: counts by severity, then every diagnostic in listing order
with listing line, file, line and column. Each message keeps its citation of the rule of the edition in force
(`EditionInfo.Cite`, kb/Work PB4950); the JSON also carries the citation as a field (section 7.3).

The rules the records and their placement follow:

- **ONE diagnostic record for every phase.** `WiseOwl.Cobol.Frontend.Diagnostics.Diagnostic(Code, Severity, Message,
  Location, Span)` is it; `Location` is a `SourceLocation?` (null only for a backend diagnostic that names no
  position: the binder's sink locates a report made with no cursor at the start of the text, `DiagnosticCursor.StartOfText`). The seam carries no
  second record (rule 4): the backend reports the front end's `Diagnostic` (`BackendArtifact.Diagnostics`,
  `RoslynBackend.Neutral`), placed by its COBOL source position like every other, never by a position in generated code: the
  `#line` directives (section 6.9) make Roslyn report at COBOL positions, and the CIL back ends report at them natively. A
  backend diagnostic with no COBOL position goes to the summary.
- **The binder's records.** `EditionContext.Records` holds every error and warning in report order, each made by the one
  `EditionContext.Record` from the cursor (`LocationOf(Cursor)`, or no location when no cursor is set; a diagnostic about
  a skeleton read from the repository is located at its EXPANDS entry with the expansion's name in its message).
  `EditionContext.Diagnostics` and `Warnings` are `IReadOnlyList<string>` views (`Diagnostic.ToString`, that is
  `Diagnostic.Render`); `HasErrors` counts records; `WithdrawWarningsOf` removes
  records. The once-per-fact rule keys on the rendered line.
- **The resultant line, and its frame.** The text stages report in numberings of their OWN (each stage
  that maps text builds a `SourceLineMap` of its own), so a resultant line is meaningless without the numbering it is in.
  The fact therefore lives where the mapping happens: `SourceLocation` has `ResultantLine` and `Frame`, set ONLY by
  `SourceLineMap.Locate` (the one resultant-to-physical mapping), and each `SourceLineMap` has a `Frame`, a process-unique
  number. Every diagnostic located through a map (the parser's, the lexer's, the post-parse screens', every bind diagnostic)
  carries them; one located by a text stage carries that stage's frame. The listing uses the
  resultant line only when the frame is the listed pass's `LineMap` (the map the reported parse and the bind located
  through), so a line of another numbering can never pick the wrong inclusion.
- **`CompilerDriver.Result.Diagnostics`.** Every return of the body carries the records of the source's
  diagnostics: the front end's bag, the binder's records, each expansion's own compilation's records moved to its EXPANDS
  entry (`ExpansionAssemblies.AtTheEntry(Diagnostic, ...)`, the one decider), and the backend's errors. It is the result's
  only list: the CLI prints each record's `Diagnostic.Render`, warnings then errors (`DiagnosticList.Warnings` / `Errors`, the
  one split by severity), and the tests ask the records. A fault of the command line or of the host (the source file is
  missing, the host refused an output, a listing file could not be written) and the line that heads a failed expansion's
  errors are records too (`Diagnostic.OfTheHost`): they have no code and no position, print their message alone, and are not
  diagnostics of the source, so the listing does not hold them (`Diagnostic.IsOfTheHost`).
  `ListingDiagnosticsTests.EveryPrintedDiagnostic_IsARecord_AndTheListingHoldsEachOne` holds the listing to the records. The
  test compile cache stores the records.
- **Deposit.** The one exit deposits the source's diagnostics of `Result.Diagnostics` into the collector once, after the body returns
  (`ListingFacts.DepositDiagnostics`): every return carries them, so no return point has listing code.
- **Placement.** `DiagnosticSectionBuilder` places each record through `ListingLineIndex.Place(SourceLocation)`: a location
  of the index's frame goes to the inclusion its resultant line belongs to (`ListingLineIndex.Of(int, SourceOrigin)`, the
  innermost inclusion holding the line whose file is the location's), any other to the first text that lists that
  physical line; a location in no listed file (a generated `.g.cs`, an expansion's throw-away text) is placed on no line and
  names no file, so no listing names generated source. The column is a 1-based CHARACTER position of the line's listed text
  (`ReferenceFormatMap.CharacterPositionAt`, tabs expanded, a supplementary-plane character counted once), the one column every
  listing record names (the data map's and the object-code map's too). The Listing assembly references no
  project, so it carries the rule's listing-side definition, `ListingPositions` (`Count`, `IndexAt`, `PositionAt`, `UnitsAt`),
  public so a tool reading a JSON column can use it; every renderer site and the compiler's `SyntaxSpanBuilder` ask it, the front
  end asks `CharacterPositions`, and every other front-end and listing site asks one of them; the two give one
  answer. Listing order: placed diagnostics by line and column, then the
  rest in report order; ids are 1-based in that order; `ListingLine.Diagnostics` names the ids on each line.
- **Text.** Under a printed line, per diagnostic: a caret row when the line is printed whole as written (one row, no
  replacement), at the column counted in positions (a supplementary-plane character is one); then
  `==> severity CODE (col n): message` from the source text's column, wrapped at the page width under the message
  (`TextListingRenderer.DiagnosticRows`, `Indented`). A diagnostic on a line the listing does not print is in the summary
  only. The summary (`SummaryRows`) starts a page after the source section with the heading line `DIAGNOSTICS`: the counts
  (`Errors: n   Warnings: n   Information: n`), then each diagnostic as `line  severity CODE file(line,col): message`
  (`-` for no line), wrapped; its page heading names the first outermost program (section 6.1).
- **Witnesses.** `DiagnosticRecordsTests` (Unit: the records and their views, the resultant line and frame, the severity map),
  `ListingLineIndexTests.ALocation_IsPlacedInTheBlockOfItsResultantLine_OnlyInTheIndexsFrame`, `TextListingRendererTests`
  (caret, wrap, summary), `ListingCitationTests`; `ListingDiagnosticsTests` (Conformance: a bind error placed, printed and
  cited, run in a directory whose path is shorter than the page and in one longer, so the summary entry wraps on every host and is
  asserted whole, never as a substring of one row; the second copy of a copybook copied twice; one record per printed diagnostic) and the anchoring assertion of
  `ListingOutcomeTests.AFailedParse_ListsThePassWhoseDiagnosticsAreReported` (section 4.4).

### 6.4 Options

Every option of the compilation with its value and whether it is the default: each public property of
`CompilerDriver.Options`, the edition, `--permissive`, the listing request itself, the back end used, the compiler version (the assembly's
informational version), the runtime version, the .NET runtime version and the host operating system. Built from one table
in `OptionsSectionBuilder`, with a row for every public property of `CompilerDriver.Options`. The compiler and
runtime versions, and the page heading's, are spelled by one function, `ListingBuilder.VersionOf` (an assembly's
informational version, else its assembly version), so the rows of one listing spell their versions alike.

- **The table lives in the composition root.** The builder's layer (`compiler.listing`) may not name `CompilerDriver`
  (section 4.2), and the table must read `CompilerDriver.Options`, so `OptionsSectionBuilder` is in the namespace
  `WiseOwl.Cobol.Compiler` beside the driver, and the driver deposits its rows in `ListingFacts` as plain `ListingOption` values, built
  after the back end ran and only when the options section is asked for.
- **At least one row per settable public property** of `CompilerDriver.Options` (`OptionsSectionBuilder.Table`, each row naming its
  property by `nameof`, the command line's spelling of the option and of its value; the edition has two, `--std` and `--permissive`), and the listing request expands into one
  row per settable public property of `ListingRequest` (`RequestTable`: `--listing-output`, `--listing-format`,
  `--listing-sections`, `--listing-page-length`, `--listing-page-width`). Then the `--backend` row, which no property
  of the options holds because the host composes the back end: its name, `Default` for the one a
  compilation uses when none is named. Then four `Host` rows: `compiler`, `runtime` (the
  `WiseOwl.Cobol.Runtime` assembly's informational version), `.NET` and `operating system`. The edition is the `--std` row
  (`85 (ANSI X3.23-1985)`).
- **Default means the library's default.** `ListingOption.Origin` is `Default` when the value is spelled as
  `new CompilerDriver.Options(source)`'s (or `new ListingRequest()`'s) is, `Specified` otherwise, and `Host` for a fact of the
  compiler or the host. Three rows decide it themselves: the source, which has no default; the output path, whose default is
  DERIVED from the source path (`Row.DerivedFrom`): it is the default when `OutputPath` is null, whatever path it derives to; and
  `--listing`, whose default is the edition's: on at `--std 85`, off at the later editions.
- **The table covers both types by behaviour, not by name alone** (`OptionsSectionDriftTests`): every
  settable public property has a row and no two rows read one property; at the defaults every option row is `Default` but the
  source and a listing asked for at an edition that does not require one; and for each property, setting it ALONE to another value
  changes exactly its row, which becomes `Specified`, besides the rows `DerivedFrom` it.

### 6.5 Program map (nested programs)

Every program, function, class, factory, object and method: its name, kind, nesting depth, containing program, and first and
last listing line; and for a program or function, once bound, COMMON / INITIAL / RECURSIVE / IS PROTOTYPE, its externalized
name and the .NET type it became. The names, kinds, nesting and ranges are the source's (`ProgramRangeBuilder` over
`SourceUnitFacts`, from the parse tree, so they
exist on a failed bind); the attributes are the symbol table's program entries'.

The text listing prints the map
as the `PROGRAMS` section (`ProgramMapText.Rows`): one row per unit in text order, its id, kind, first and last
listing line, and its name indented two columns per level of nesting, so a contained unit stands under its container.
After a parse that recovered (`ListingHeader.Parse` is `Recovered`, section 6.1) the map ends with a blank row and
the note `TextListingRenderer.RecoveredNote` composes: the source units are only those the recovery kept.

The attributes are `ListingProgram.Attributes` (`ListingProgramAttributes`: COMMON, INITIAL, RECURSIVE, IS
PROTOTYPE, the externalized name, the .NET type `BoundUnit.ClassName`), printed on a row under the program
(`ProgramMapText.AttributesText`). The join needs no name comparison: the program entry is declared at the unit's first token
(`BoundUnit.DeclaredAt`), which the one index places on a listing line whose `Program` is that unit
(`DataMapBuilder.ProgramAttributesOf`). They are present when the program map or the data map is asked for and the bind accepted
the program. A class, interface, factory, object or method has none: only a program unit's entry carries program attributes.

### 6.6 Data map: a view of the symbol table

Every data item of every program, in definition order, including those GnuCOBOL omits (INDEXED BY indexes, level-78 and
CONSTANT entries, condition-names, level-66 entries, the items the standard defines implicitly where an entry names them,
marked as such: a CAPACITY IN register (ISO §2023:13.18.38.3 SR30) and the record area
of a CD (ISO §1985:XIV.2.2.4 GR2)). The compiler's own temporaries are no declared name and have no entry.
The data map is a VIEW of the symbol table's data, index, condition, constant, report and
cd entries (section 4.1); it does not walk `DataBindResult.Forest`
or any binder type. Each attribute is a decision the binder takes and records on the symbol it takes it for:

| Column | Decided by |
|---|---|
| level, name, definition position | the data division binder when it declares the item (`DataEntryBinder.BindEntry`, from `DataItem.Level`, `CobolName`, `DeclaredAt`) |
| section | the same (`DataItem.Section`, `EntrySection`) |
| usage, picture, category | the same, once the picture is settled (`PicInfo`, `DataItem.PictureText`) |
| OCCURS / DEPENDING ON / INDEXED BY | the same (`DataItem.Occurs`, `OccursSpec`, `Indexes`); the DEPENDING ON object and each index are entries of their own, linked by entry id. A table of dynamic capacity (Format 4) carries no minimum or maximum: `DataAttributes.DynamicCapacity` (`FROM`, `TO`, `INITIALIZED` as written, from `OccursSpec.InitialCap`, `ExpectedMax`, `Initialized`) is the fact, and the row prints `OCCURS DYNAMIC [CAPACITY IN #id] [FROM n] [TO m] [INITIALIZED]` (§2023:13.18.38.4 GR16, GR17); the table links to the implicit register its CAPACITY IN phrase names (`DynamicCapacityAttributes.CapacityRegister`, §2023:13.18.38.3 SR30) and the register back (`CapacityOf`, printed `CAPACITY OF #id`), as a DEPENDING ON object is linked by entry id |
| REDEFINES / RENAMES | the redefinition and renames passes (`DataItem.RedefinesTarget`, `Renames`), as entry ids |
| GLOBAL / EXTERNAL / BASED | the declaring binder (the entry's GLOBAL clause, `DataItem.IsDescribedExternal`, `IsBased`) |
| offset in its record (first occurrence), length in character positions and bytes | the layout step that computes them (`RecordLayout.OffsetInRootWithEveryIndexOne`, `ItemLength.Positions`, `RecordLayout.OccupiedBytes`), once the sizes are final |
| the native field and its .NET type | the storage-form decision (`StorageForm`, taken in Bind): the field's name (`DataItem.ClrName`, `StructName` for a group's record struct) and the .NET type the decision requires (`NativeInt` -> `long` or `Int128` of n digits, `CharImage` -> a character image of width n, `NativeFloat`, `DynamicTable`, `ObjectRef`, `PointerRef`, `TierBWindow` -> a window of a redefinition class), spelled by `DataItem.Carrier`. The map names a table of dynamic capacity's field as `dynamic table of <element type>` (`DataItem.ListedFieldType`), never the runtime class that holds it. It is the binder's decision behind the backend-neutral seam, so it names no emitted source and is the same for the Roslyn and the CIL back ends |

Files get a file map, a view of the file entries: the file-name, organization, access, record keys, the record area and
the connector's name. The record keys are the RECORD KEY's and each ALTERNATE
RECORD KEY's (the key as written, the entries it is made of, the DUPLICATES phrase) and the RELATIVE KEY item; the record
area is the file's record entries; the file map also lists the reports its REPORT clause names. A file connector is held
in the run unit's registry under a NAME, not in a native field: the file map gives that name (`FileModel.ConnectorKey`,
the program's path and the file-name, or an EXTERNAL file's external name) and, for a file of an object or a factory, the
field that holds each object's own connector key (`NamingConvention.InstanceFileKeyName`). So the table is finished after the run unit
names every connector (`CompilationGroupBinder`).

- **The snapshot is plain values in a layer of its own.** `SymbolTableSnapshot`, `SymbolEntry`, `NameClass`, `SymbolPosition`
  and one attributes record per class (`ProgramAttributes`, `DataAttributes`, `ConditionAttributes`, `IndexAttributes`,
  `ConstantAttributes`, `FileNameAttributes`, `ReportAttributes`, `CommunicationAttributes`, and `NameAttributes` for a class with none)
  live in `WiseOwl.Cobol.Compiler.Symbols` (src/WiseOwl.Cobol.Compiler/Symbols/), the layer
  `compiler.symbols`, which depends on nothing; the binder, the listing builder and the driver may use
  it. So the builder reads the table and cannot reach a binder type.
- **Attributes are read off the symbol once the bind is finished, not written beside it.** Writing them into the entry as the
  binder decides them would store every fact twice, on the symbol the binder
  decides it for (`DataItem`, `FileModel`, `Condition88`, `IndexDeclaration`) and on the entry, kept in step by nothing (one
  decider, rule 4). The binder records each decision on its symbol, and the offsets are final only when the layout is.
  So `SymbolTableFinish.Of` (binder layer, after `ElementBinders.Freeze`) writes each entry the bind made into a `SymbolTableWriter`,
  and `SymbolTableWriter.Snapshot` reads every entry's attributes then, from the frozen `DataBindResult` of each
  unit: the level, `DataItem.Section`, the usage (`UsageFamilies.UsageWord`), `PictureText`, the category, `OccursSpec`
  (minimum, maximum, the DEPENDING ON object), `Indexes`, `RedefinesTarget`, `Renames`, GLOBAL, EXTERNAL, BASED, the offset
  (the first occurrence's, none in a table of dynamic capacity; `RecordOffsets` walks each record once), the length
  (`ItemLength.Positions`) and the bytes (`RecordLayout.OccupiedBytes`).
- **The .NET type has one spelling.** It is `DataItem.Carrier` (over `DataItem.IsStringCarrier`
  and `PicInfo.Carrier`, the one carrier decision), which `DataItem.ListedFieldType` composes for a table (a binder-owned `Carrier`, kb/Work PB6849); the data
  map prints `DataItem.ClrName` and `ListedFieldType`, and an index-name's cell `long`, the type the record struct's field and a
  method's per-activation local are declared with (`SymbolTableFinish.IndexCellNativeType`). Both are the binder's decision,
  the same for every backend; `StorageForm` carries no spelling of its own.
- **What the table holds.** Every name a source element declared, in definition order: each record's entries in the order
  written (FILLER included, each level-88 under its conditional variable, each INDEXED BY index-name under its table, a named
  CAPACITY register after its table's subordinates, marked implicit, the level-66 entries after their record), the type
  declarations (`ForestSlice.TypeDeclarations`: listed where written, with no offset, bytes or field, since "A type declaration has no
  storage associated with it", ISO §2023:13.18.58.4 GR2), the constant entries (a constant
  makes no data item, ISO §2023:13.10.4 GR1), the file-names (`FileModel.CobolName`), each report
  description entry with its report group description entries (`ReportScope.Declared`, `ReportModel.WrittenEntries`: stored
  nowhere of their own, so no offset, bytes or field), and each CD's
  cd-name with the implicit description of its record area (`CommunicationSlice.Declared`), ordered by their positions. The
  source elements are each program unit, the OBJECT and FACTORY of each class with each method's own LOCAL-STORAGE and LINKAGE
  entries and type declarations (`OoMethodSymbol.Binding`, `OoMethodDataScope.TypeDeclarations`), and each interface's methods. Compiler
  temporaries are no declared name and have no entry. A condition-name carries its position (`Condition88.DeclaredAt`, copied by
  `CopyOnto`); an index-name stands on its table's entry; a file on its SELECT entry (`FileModel.EntryAt`). A level-1 entry of a
  CD's area or record is owned by its CD, as a report group's is by its report.
- **A report group entry is described by the item its data-name names.** "The data-name is the name of the sum counter, not the
  name of the associated printable item" (ISO §2023:13.18.54.4 GR5), so a SUM entry is never listed as its printable item, nor
  one without a COLUMN clause as a group. The binder records, where it makes each item, the one item each written entry
  describes (`ReportEntry.Item`, written by `ReportEntry.Describe`): a SUM entry's counter register first, else the printable
  item, else, for an elementary entry with a PICTURE and no COLUMN clause, the unprintable item (ISO §2023:13.18.53.4 GR3: it
  "defines an unprintable item"), analysed once by the printable item's analyzer; a group entry has none.
  `ReportSourceFamily.Category` reads the same item, so SR4's "numeric data item"
  and the data map read one answer. A sum counter is listed with category NUMERIC and its digits as its length, and no picture
  or usage: it "is a conceptual data item that behaves as a data item of the category numeric" (GR1). The entry is declared as
  that item, so an attribute naming the counter names the entry.
- **No field for a LINKAGE item; a type declaration's condition-names and index-names are marked.**
  "The linkage section describes formal parameters and returning items" (ISO §2023:13.7.1): their storage is the
  activating element's, and the compiled code holds only an argument carrier whose form the backend picks per calling convention
  (a program's `ref` parameter, a method's formal pointer and local), which no bound fact names. So a LINKAGE item has no native
  field or type, as an entry of a type declaration has none. A method's LOCAL-STORAGE item's native field is the method's local
  variable of that name and type. A condition-name or index-name of a type declaration's entry is marked `TypeDeclaration` like
  the entry (`ConditionAttributes`, `IndexAttributes`), and the index-name has no field either.
- **A copy stands where its clause is written.** A TYPE or SAME AS clause's effect is "as
  though the data description identified by type-name-1 had been coded in place" (ISO §2023:13.18.57.4 GR1), but a copied entry
  keeps its template's `DeclaredAt`. The table places every data entry by ONE answer, `SymbolTableFinish.WrittenAt`: the entry's
  `DataItem.ReferenceSite` (the entry that wrote the clause), whose position is its own for a written entry; a copy's
  condition-names and index-names stand on the same line. So a copy belongs to the program, the line and the margin of its
  reference, and the type declaration's lines carry only the declaration's own facts. `TypeExpansion.CloneRenamesOnto` records
  `ClonedFrom` like every other copy, so a level-66 entry of a type is placed the same way.
- **The data map is numbered once.** `DataMapBuilder` decides which entries it lists by one predicate, the entry's attribute
  record (`DataMapBuilder.Listed`: data, condition, index, constant, report and cd attributes), and numbers them once
  (`DataMapBuilder.ItemIds`); each item's `Id`, every link inside the data map and the file map (owner, DEPENDING ON, REDEFINES,
  RENAMES, indexes, a file's records and keys) and the cross-reference's `ListingSymbol.DataItem` read that one numbering, which
  `DataMapBuilder.Build` returns with the map (`DataMapBuilder.DataMap`) for `ListingBuilder` to hand to `CrossReferenceBuilder`
  (`ListingDataMapTests.TheDataMapsIds_AreTheNumberingTheCrossReferenceLinks` holds it).
- **The program a name belongs to is placed, not carried.** A data map entry's `Program` is the innermost program of the listing
  line its declaration stands on (`ListingLine.Program`), so the snapshot carries no unit and no name is compared.
- **What is finished, and when.** `EditionContext.RecordsSymbols` (the driver sets it through `ListingFacts.ReadsSymbols`)
  finishes the program entries; `EditionContext.RecordsNames` (`ListingFacts.ReadsNames`:
  the data map or the cross-reference) every other name. The standard listing holds the program map and not the data map, so it finishes only the
  program entries: finishing every name for it would put the standard listing of a small program over its 10 % budget (section 9).
- **Text.** `DataMapText.Rows`: a row per entry (id, line, level, kind, the name indented under its owner, offset, length, bytes,
  usage, picture), the rest on a row under it (`DataMapText.Details`), then the file map. The margin (section 6.2) is
  `ListingMargin(Item, Offset, Length, Usage)`, made once by `LineAnnotationBuilder.MarkMargins` for each line that declares a
  data item, printed by `TextListingRenderer.WithMargin` from column 100 on a page at least 132 wide.
- **Witnesses.** `ListingDataMapTests` (Conformance: every name in the order written with its line, each offset, length and
  byte count derived from the PICTURE character-strings and §2023:13.18.40.4 GR14, §2023:13.18.38.4 GR4, §2023:13.18.44.4 GR1 and
  §2023:13.18.45.4 GR2, the links between entries, the file map, the program attributes, the margin equal to the data map's
  facts and printed from column 100, a bind error's reason, no data map when none is asked).

### 6.7 Cross-reference

Symbols: data items, condition-names, index-names, procedure-names (sections and paragraphs), files,
programs (CALL targets and units: a program the compilation group defines, or the external program a CALL or CANCEL literal names where it
defines none), and copy members (from the inclusions). Each use is one `ListingReference(Symbol,
Line, Column, Length, Use)` with `Use` one of:

- `Defined` - the declaration (`DataItem.DeclaredAt`, a paragraph header, a file control entry's SELECT, a PROGRAM-ID, a COPY
  statement). A file is declared at its SELECT entry
  (`FileModel.EntryAt`): the file-name of an FD or SD "shall be specified in a file control entry" (§2023:13.4.5.3 SR1,
  §2023:13.4.6.3 SR1), so it is a reference to that declaration (its slot is labelled `ref`), and each name has one `Defined`
  occurrence. Likewise the data-name of OCCURS DYNAMIC's CAPACITY phrase is a definition (`def`): a SET statement's operand
  "shall reference a data item defined in the CAPACITY phrase" (§2023:14.9.39.3 SR29). The `Defined` reference is the
  ENTRY's own position, where section 6.6 places it (a data description entry at its level-number, an index-name on its table's
  line, a program at its first token), so a definition is no name of its line (`ListingLine.Names` holds references only);
- `Read` - an occurrence at no store position of its statement;
- `Written` - an occurrence at a store position of kind `Write` or `WriteInPart`;
- `Modified` - an occurrence at a store position of kind `ReadWrite` (ADD TO, SUBTRACT FROM, INSPECT REPLACING, a STRING
  POINTER, ...).

Procedure references carry the transfer kind (PERFORM, GO TO, ALTER, USE, SORT INPUT/OUTPUT PROCEDURE) and build the
PERFORM graph; CALL references build the call graph; a file reference carries its verb. Sorted by name (Annex C fold of
the name, `CobolNames.UpperFold`, a copy member's text-name included), then by line. A symbol defined and never referenced is flagged.

#### 6.7.1 The symbol table: the one store of names, its entries, its occurrences, its invariants

The bound tree cannot answer "where, and how": a `Place` carries no position, `BoundReferences.Of` yields places, and
`BoundStores.StoreKindOf(BoundStatement, DataItem)` answers once per item. For `ADD WS-A` / `TO WS-B` written on two
lines both uses would get the statement's line, and in `MOVE WS-X (WS-X) TO WS-X` the three uses of one item would get
one kind. So the binder has ONE symbol table, `SymbolTable`
(`src/WiseOwl.Cobol.Compiler/Binding/NameTables/`), which holds every name table and records each reference where it identifies
the name, and the listing reads only the table's finished snapshot
(`src/WiseOwl.Cobol.Compiler/Symbols/SymbolTableSnapshot.cs`):

```csharp
internal sealed record SymbolEntry(int Id, NameClass Class, string Name, SymbolPosition DeclaredAt,
    SymbolAttributes Attributes,                   // one record type per class (section 6.6)
    IReadOnlyList<SymbolOccurrence> Occurrences,
    string Fold,                                   // the name's Annex C fold, the cross-reference's sort key
    int? Repeats);                                 // the first expansion's entry of the same word

internal sealed record SymbolOccurrence(
    SymbolPosition At,                             // resultant line and column of the reference's first token
    int Length,
    SymbolUse Use,                                 // Defined | Read | Written | Modified
    SymbolPosition Statement,                      // the statement it is written in
    string? Verb);                                 // that statement's verb as written
```

The table is in the BINDER layer (namespace `WiseOwl.Cobol.Compiler.Binding.NameTables`), not the model: it owns tables of
binder types (`FileModel`, `ReportModel`, the OO symbols) and resolves through the binder, so it cannot be backend input. It is
one store and not one class: `SymbolTable` composes one type per name class (`DataNames`, `ConditionNames`, `IndexNames`,
`FileNames`, `ReportNames`, `ProcedureNames`, `ConfigurationNames`, `ConstantNames`, `TypeNames`, `PrototypeNames`, ...), each in
a file of its own in that namespace (`DESIGN-architecture-review.md` §8.3 (10)). When the bind finishes, `SymbolTableFinish.Of` makes the
immutable `SymbolTableSnapshot`, entries and occurrences only, no binder type.

**The table's invariants.** The listing can trust the table because of these:

| Invariant | Held by |
|---|---|
| A name table is the symbol table's | ownership rule (1) |
| `Identify`, and for the compilation group's object-class-names and interface-names `ObjectClassNames.Lookup` (which `Resolve`, its diagnosing half, calls), are the ways from a written name to a symbol, and the recording points | rules (2) and (3), and only the table makes `IdentifiedName` and `OoNameResult`, the two lookups' answers |
| A declaration question cannot answer a reference (`DeclarationFact`) | rule (4) |
| Name equality is the table's | rule (5) |
| Every name the programmer wrote to USE something is one occurrence | every name slot of the grammar carries a classifying label (DESIGN-frontend-grammar.md section 3.17), and `ReferenceOccurrenceDriftTests` demands one occurrence for each |
| Each occurrence carries its true store kind | the statement funnel's pairing (`StorePositionsOf`), checked by the same test |

- **ONE recording point.** A list of resolve paths is no guarantee, since a list can be incomplete. The occurrence is recorded
  where a written name becomes a symbol, and two mechanisms, neither of which needs a list, hold that:
  - **(a) The name tables are private to the store.** `SymbolTable.Identify<T>(ParserRuleContext written, NameClassOf<T> wanted,
    bool report, ...) -> IdentifiedName<T>?` is the lookup of an element's names, where `written`
    is the name as the parser read it and the token `wanted` (one of `NameClasses`) says which class the position admits and the
    type its answer is. A second overload takes a `WrittenWord` (a token and the word's span in it) for a name no parse rule holds
    alone: a subscript of a LENGTH OF operand (§2023:13.10.3 SR3), an integer constant-name in a PICTURE character-string's
    repetition (§2023:13.10.3 SR2), a function-name read off a token. The classes whose answer is a candidate set or a sum have
    a typed method each beside it: `IdentifyDataName`, `IdentifyConditionName`, `IdentifyIndexName`, `IdentifyRecordKeyName`,
    `IdentifyProcedure`, `IdentifySumCounter`.
  - **(b) The name slots come from the grammar** ("Name slots and their labels" below): nothing lists a slot by hand.
- **The ownership rules.** The store is every type of the namespace `WiseOwl.Cobol.Compiler.Binding.NameTables`.
  (1) A table keyed by a COBOL name whose value is a binder type belongs to the store. (2) Outside the store, no code uses or declares a member that
  takes a `CobolName` and returns a binder type. (3) A member that takes a
  `string` and returns a binder type takes no COBOL name in it: its string is a C# identifier, a message or a clause
  keyword. (4) Every member of `Declarations` returns `DeclarationFact`, `bool` or a
  collection of `DeclarationFact`, so no declaration question leaks a symbol. (5) A comparison of a symbol's name with a written
  name is the store's, since it is a lookup without a table. What may stay outside is a comparison that resolves nothing:
  KEYWORD (a written word against a fixed word of the standard or the implementor: FILLER, ZERO, ALL, LINE-COUNTER,
  an intrinsic, exception or implementor-name), SAMESYMBOL (two already-resolved symbols compared: type equivalence,
  OO conformance), EXTERNAL (an externalized or repository-record name from compiled metadata) and MESSAGE (the
  wording of a diagnostic). The runtime's own uses (CALL by name at run time, ASSIGN resolution) are outside the
  binder and outside the rule. Every comparison is the Annex C fold (`CobolNames.Same`, `CobolNames.Comparer`,
  `WiseOwl.Cobol.Runtime`). No test checks the rules: a review of a change to the binder does.
- **The name key is a type.** A table is keyed by `CobolName` (a `readonly record struct` holding the Annex C fold of
  the word, `CobolNames.UpperFold`), made by the store. A table keyed by something that is no COBOL user word is keyed by a type that says so:
  `StandardWord` (a word the standard or the implementor defines: the intrinsic catalog, the implementor-names),
  `ExternalizedProgramName` (the AS NESTED callees: a CALL's literal-1 forms, §2023:14.9.4.3 SR15, compared by the implementor's
  mapping rule exactly as the run-time program table compares it), `ExternalizedMethodName` (a method roster: an INVOKE names its
  method by literal-1 or identifier-2, §2023:14.9.23.2, against the method's externalized name, §2023:11.7.4 GR1b), `ClrTypeName`.
- **`Identify` keys one word.** A name is ONE word and a COBOL word is one token (`cobolWord`, `CobolWords.g4`), so the key is that token's
  text. A context of several tokens denotes no name and `Identify` answers null: `GetText()` glues tokens, so
  `FUNCTION EXCEPTION-FILE (A - B)` would bind to the file `A-B`. The rule is the table's, so no caller can bring the glued-text hazard back.
  A REFERENCE RULE's words are read from the context's children, never its glued text: a procedure-name's head and qualifier
  (`ProcedureNames.ProcedureWords`), a report-section name, a `dataReference` (`WrittenQualifiedName.Of`). A reference that writes no name is no name:
  `WrittenQualifiedName.Of(dataReference)` answers null for a
  LINAGE-COUNTER, LINE-COUNTER or PAGE-COUNTER reference, whose `cobolWord` is its file-name or report-name QUALIFIER
  (§2023:8.4.2.2.2 Formats 7 and 8), and for a recovery node with no word.
- **A function-prototype-name is keyed by the word the directive made of its token.** A function-name reaches
  every function lookup as `FunctionWord.Name`, the word the >>COBOL-WORDS directive left (§2023:7.3.10.4 GR2 to GR4), resolved
  once from the token, never its text, whether the reference writes FUNCTION, omits it or is SET's prototype operand.
- **`report` separates a reference from a probe.** With `report: true` `Identify` records the occurrence, and for a
  configuration-section name the §2023:8.3.2.2 USE of the word in the census of the element it is written in. A probe
  (`ReferenceResolver.Probe`, `ProbeDeclaration`, `DescribesOwnItem`, and every classifying predicate) passes
  `report: false` and records nothing.
- **A position's reach and site are inputs.** A position that names only the element's OWN entries (an FD or SD's file-name, §2023:13.4.5.3 SR1,
  §2023:13.4.6.3 SR1; I-O-CONTROL SAME AREA; APPLY COMMIT; a SUM clause's UPON operand) passes `NameReach.Own`, so it does not find a container's GLOBAL
  name. The reach selects which declarations of the class are searched, never whether a declaration of another class competes: an
  unqualified report group reference counts the data items of the spelling at every site (§2023:8.4.2.2.3 SR1; witness
  `conformance:cases/13.18.54-SUM/pb5775-upon-homonym`). A procedure-name resolves from where it is written, its method (a
  method's procedure-names are its own, §2023:8.4.6.1) and its containing section (§2023:8.4.2.2.1 SR6), which the caller states as a
  `ProcedureSite`, since a USE FOR DEBUGGING subject is resolved when no cursor stands at it. A report clause states its
  `ReportSite(Report, Varyings)`: the enclosing report (§2023:13.18.53.3 SR4, "a sum counter
  defined in the current report") and the VARYING counters in scope (§2023:13.18.64.3 SR2).
- **A qualifiable name's identification is its candidate set.** A reference to a data-name, condition-name or index-name is
  ambiguous only when its qualifiers leave two declarations (§2023:8.4.2.2), so its class's typed method answers the set
  (`NameCandidates<DataItem>`, `List<Condition88>`, `NameCandidates<IndexDeclaration>`), and the caller's verdict counts it
  (`NameResolution.DataItemNamed`, `NameResolution.ResolveIndexName`). The set is typed and unboxed: every subscript name is asked several times per
  reference, and boxing it in an `IdentifiedName` would cost every compilation without a listing objects per ask (section 9's `None` budget).
  A procedure-name several procedures carry (`ProcedureCandidates`) and a report-section name that reaches several entries
  (`ReportCandidates<T>`; §2023:13.18.54.4 GR1 gives every SUM entry its own counter, and two RDs may name a group alike) answer
  every candidate too, and the class's funnel words two or more.
- **A data division clause's operand is a `WrittenDataName`.** It is resolved after the
  data division is declared, from the MODEL (`FileModel`, `OccursSpec`, ...), which holds no parse tree, and an entry decoded from a
  repository (`RepositoryCodec`) has no tokens at all. So the model keeps the written words of data-name-n and where they stand
  (`Line`, `Column`, `Length`), made by the one capture `DataNameOperands.KeyReference`, and only the table resolves it:
  `IdentifyDataName(WrittenDataName, Scope)`, `IdentifyEntryClauseOperand` (OCCURS DEPENDING ON and SAME AS, with
  §2023:8.4.2.2.1 SR5's implicit qualifiers), `IdentifyRegionOperand` (OCCURS KEY and RENAMES), `IdentifyWithin` (a
  SORT table key, §2023:14.9.40.3 SR14a). A CAPACITY phrase's data-name-3 is no operand: it DECLARES the register (§2023:13.18.38.3 SR30).
- **A name a symbol carries is resolved from the carrier.** A restricted pointer's USAGE TO phrase (§2023:13.18.60.4 GR25), a
  TYPE clause's type-name, an object-reference description's class and a RAISING element are text or a key on a symbol; their
  readers hand the table the item, descriptor or bound node (`PrototypeNames.ProgramSignatureOf(DataItem)`,
  `TypeNames.TypeDeclarationOf(DataItem, TypeNameCarried)`, `ObjectClassNames.ClassOf`), never the name. A REDEFINES clause's
  data-name-2 is resolved by its placement (§2023:13.18.44.3 SR2, SR6 and SR10): `LinkRedefinitionsPass` links each redefiner to its
  entry, or reports it unfound (COBOL1577 or COBOL1654) and clears the clause, before it links the next item, so a later redefiner
  never sees an unresolved one; it runs before the size limit is checked, because a redefining bit group's
  extent depends on its target, and `ResolveRedefinesPass` screens linked pairs only.
- **Declarations cannot answer a reference.** The declaration questions (does this name exist
  in this scope, does it conflict with another declaration, is its description still open) go
  to `Declarations` (the instance is `SymbolTable.Declared`), whose answer names no symbol: a `DeclarationFact` is a kind (screen entry, alphabet-name, constant-name,
  index-name, condition-name, type-name, file-name, cd-name, report entry, ...), the depth of the declaring element and what a
  message says of it. A reference needs a symbol, and only
  the table's lookups hand one out. An enumeration in declaration order (`VisibleFiles`, `OwnFiles`) and a qualifier test that
  answers a `bool` (`CdQualifies`, `FileQualifies`) are no lookup by name.
- **The tiers.** One word means the nearest declaration (§2023:8.4.6.2.1 GR3), and the ranking crosses the classes
  (`NearerNameHides`, `NameSet.NearestInNameSet`):
  - *A method's names* are its `MethodTier`'s, one table set per method, and `MethodTiers.Declares` asks every table of it, so a
    method's declaration of a spelling in any class hides the object's (§2023:11.7.4 GR5).
  - *A container's names reach the contained element.* The configuration-section names, the REPOSITORY specifiers and the GLOBAL
    names join the contained element's tables one level farther out (§2023:12.3.4 GR1, §2023:12.3.8.4 GR10,
    `SymbolTable.InheritConfigurationNames`, `ContainerGlobals`), each answering the container's own entry.
  - *The compilation group's names* are no one element's. The object-class-names and interface-names are `ObjectClassNames`', one per
    group, since a class definition is a source unit built before any element binds, and one element's REPOSITORY names another
    unit's class (§2023:8.4.6.4). `Lookup(site, written, want)` is `Identify`'s twin: it takes the word, one token, and the SITE,
    whose element's REPOSITORY scope resolves it (`RepositoryScope`) and whose census records its use; `Resolve` calls it and words the diagnostic.
    What the tier answers without recording is no reference: `ResolveSpecifier` (what a specifier, a declaration, stands for,
    §2023:12.3.8.3 SR6, SR9 and SR16) and the carrier readers. The outermost PROGRAM-ID and FUNCTION-ID units by word are
    `ProcedureUnitNames`' (§2023:12.3.8.3 SR10, SR14), and the parameterized definitions and their expansions `ExpansionNames`'
    (§2023:9.3.12), a table of its own because `ObjectClassNames` is built from the definitions the expansion produces.
  - *Before an element has a table*, its words are parse-tree questions answered with the table's one equality: the AS phrase of
    PROGRAM-ID, FUNCTION-ID, CLASS-ID, INTERFACE-ID, METHOD-ID or a specifier may write a constant-name (§2023:13.10.3 SR2,
    `PreBindConstants`), an end marker repeats a name (`EndMarkerNames`, §2023:10.7.3 SR2 to SR9), and a `>>TURN` directive's
    file-name is matched against the statement's identified file (`FileNames.DirectiveNamesFile`, §2023:7.3.25.4 GR6, GR8). The
    procedure division header binds inside the data division's bind, so its operands are identified among the element's LINKAGE
    records (`IdentifyHeaderOperand`, §2023:14.2.2 SR1).
- **What each class adds.**
  - *Program-prototype-names and function-prototype-names* are two user-defined words (§2023:8.3.2.2), each with its scope rule
    (§2023:8.4.6.8, §2023:8.4.6.6). `PrototypeNames` owns both: the REPOSITORY specifiers as written and the refused ones
    (§2023:12.3.8.2), and the prototypes they resolve to with the containing definitions (`RepositoryPrototypeBinder`).
    The AS phrase of a CALL, CANCEL's operand, a program-address-identifier and every form of function reference are `Identify`.
  - *A THROUGH range's `IN alphabet-name-1`* is carried as a `RangeCollationId`, an IDENTITY the unit's binder makes once per alphabet
    it names, never a name or a position: a level-88 node crosses units. A container's GLOBAL condition-name is rendered
    in every contained program that references it (§2023:13.18.27.4 GR2), and a clone of a GLOBAL TYPEDEF's condition-name keeps
    the template's phrase, so a position read against the contained program's list would name another alphabet's carrier.
    The backend's one reader, `RangeCollationFields`, finds the identity in the rendering unit's own carriers and then in each container's,
    outward; an identity no unit of the chain made fails loudly. Witness:
    `conformance:cases/13.18.63-VALUE/pb5932_global_condition_range_in_alphabet`.
  - *Report-section names.* A constant entry's length phrase names a report item before the
    report section binds (§2023:13.10.3 SR11), so the class `ReportEntry` answers the entry as the RD writes it; a SUM clause's
    data-name-1 names a bound entry that carries a value (§2023:13.18.54.3 SR4), the class `ReportSumOperand`. At COBOL-85 a sum counter is
    an operand of a data division clause (§1985:XIII.3.9.3 SR10d; `ReportNames.SumCounterOperand85`). Which file
    each RD is written to is the agreement of two declarations (§2023:13.14.3 SR1), so `Declarations.NamesReport` compares them.
  - *Record-key-names* are read off the file that declares them (`FileNames.RecordKeyNamesOf`, §2023:8.4.6.2.4), ranked with the other classes. A refused
    record-key operand is marked on itself (`AlternateKeyClause.Refused`, `KeySourceOperand.Refused`,
    `FileModel.RecordKeyRefused`, `FileKeyOperand.Refused`), never collected by name, so the key screen skips exactly the operand
    refused and not another of its spelling: `RECORD KEY IS K1` (ambiguous, COBOL1639) beside `ALTERNATE RECORD KEY IS K1 OF NOSUCH`
    reports §2023:12.4.5.6.3 SR2 (COBOL0863) on the alternate operand as well.
  - *Two references that reach their item without `ReferenceResolver.Identify`* ask the LINKAGE screen themselves
    (§2023:13.7.3 SR4): INITIALIZE's whole dynamic table (`NameResolution.ScreenLinkageReference`) and function-pointer-name-1 of a
    function-identifier (`ScreenLinkageFunctionPointer`).
- **The entries.** Every declared name is one entry of the group's one `EntryStore`, made where the binder declares it
  (`EntryStore.Enter(element, NameClass, name, at, symbol)`), which answers a
  `SymbolId`, an opaque 1-based number. Every identification hands the entry back (`IdentifiedName.Id`, `ICandidateEntries.Ids`,
  `OoNameResult.Entry`), and one without is refused, so an occurrence joins its entry by id for every class and a declaring path that
  enters nothing fails at its first reference.
  - *The id stands beside the symbol in ONE place*: the store keys each entry by its declaration's symbol (reference identity), so
    a name an element inherits holds the container's symbol and answers the container's entry with nothing copied. A class whose
    answer is no object of its own declaration enters a declaration object its table keeps (`NameDeclaration<T>`,
    `ParagraphDefinition`), and an object the binder makes LATER for an entered name answers the same entry (`EntryStore.Answer`).
  - *Where each class enters, at the position the listing places it.* A data description entry (FILLER included, each entry a TYPE or
    SAME AS clause copies in, on the line of the entry that wrote the clause, §2023:13.18.57.4 GR1, each level-88 and level-66)
    and a constant entry at its level-number; a procedure-name per declaration at the header's word; the CONFIGURATION SECTION
    names at the declaring word; a file at its file control entry (`FileModel.EntryAt`); a CD at its entry; a report at
    its RD and each report group description entry at its level-number, as a `NameClass.Data` entry (its
    data-name competes with the ordinary data-names for uniqueness, §2023:8.4.2.2.3 SR1); a prototype-name at the specifier's word, a containing definition's
    name answering that unit's own entry (`DeclareProgram`); an index-name and a
    CAPACITY register on their table's line; a type declaration as its type-name; an object-class-name
    or interface-name at its CLASS-ID or INTERFACE-ID word, an imported one and the standard class BASE at no position. The DEBUG-ITEM registers stand at no position (the
    standard declares them implicitly, §1985:XV.3.2.4 GR10).
  - *The finish only places the entries* in the order a record is written, and a drift between the bind's position and the record's fails loudly
    (`SymbolTableFinish.DeclareEntered`).
  - *What enters no entry* binds with an error: a REPOSITORY program-specifier whose literal-3 was refused, and a CAPACITY register
    §2023:13.18.38.3 SR30 refused (COBOL1523).
- **The occurrences.** They are the group's `EntryStore`'s, beside the entries: one list in the global append order, an index by written position, the place links. They exist only when
  the listing asks for the cross-reference (`EditionContext.RecordsReferences`, `ListingFacts.ReadsReferences`). ONE OCCURRENCE PER
  WRITTEN POSITION: a second identification of one written word (a probe
  and its resolution both committing, a re-asked formal, a validation pass re-resolving a clause operand) answers the first's
  occurrence, so a double record cannot be made. A candidate set records one only when it references one declaration; under `--permissive` an
  ambiguous reference records the declaration it references, the first (`ReferenceUniqueness.Referenced`). A sum counter's, a
  condition-name's and a CAPACITY register's occurrence is recorded where its binder has decided that no nearer or rival name takes the reference
  (`RecordSumCounter`, `RecordConditionName`).
- **Store kind.** `BoundStores.StorePositionsOf(BoundStatement)`
  returns `(Site, StoreKind)` for each store position the statement's WRITTEN operands occupy, the SITE being the
  instance the bound node holds: a `Place`, or, for an index-name (whose cell the bound tree holds as a field name, no place),
  the receiver node itself, a `SetIndexTarget`. The places a file connector's callback builds from a `FileModel` (the record area, FILE
  STATUS, RELATIVE KEY, DEPENDING ON) are not references written at the statement, so they belong to no occurrence. The resolver links the
  INSTANCE it built for a written reference to the occurrence recorded at the reference's first token
  (`ReferenceResolver.Linked`, `EntryStore.Link`, which copies an already-linked instance with `with { }`: equal by value, so value
  comparisons of places are unaffected). `StatementBinder.BindStatement`, the one statement
  funnel, holds a mark where its statement began and classifies the occurrences appended since (`DataBinder.ClassifyOccurrences`, `EntryStore.Classify`): an occurrence whose linked instance stands
  at a store position (found by walking from the stored place inward through the places it wraps) takes that position's kind; every other occurrence is `Read`. A subscript or
  reference-modifier operand is its own identification, so it is its own occurrence and is `Read`.
  - *A statement that stores through a whole table or an index.* A table SORT's table and keys are Modified (§2023:14.9.40.4 GR24),
    INITIALIZE's whole dynamic table Written (§2023:14.9.20.3 SR7); an index-name is Modified by SET UP BY and by a VARYING phrase
    (§2023:14.9.39.4 GR4b, §2023:14.9.28.4 GR12, §2023:14.9.37.4 GR3) and Written by SET TO (§2023:14.9.39.4 GR2).
  - *The classification asks only the places the visitor asks* (`StorePositionsAmong`): one survey pass of the exhaustive visitor notes
    each place that stands for an occurrence still to classify (`EntryStore.Awaits`), then asks the kind of those only, so a
    statement's reads cost nothing beyond the survey. `StorePositionsOf`, the walk from the statement's own places and the sites
    linked since its mark, is the PAIRING TEST's: `EditionContext.VerifiesStorePairing` (set only by the occurrence test) makes the
    funnel record each store position of a written operand that pairs with no occurrence (`EntryStore.VerifyPairing`).
  - *The use of a reference that is no store position.* `EntryStore.Use` says it, and the statement's classification keeps it. A screen-name
    (class `ScreenName`) names no data item, so
    `ScreenStatementBinder.ScreenNameOf` records the reference with the use its statement makes: ACCEPT and SET ATTRIBUTE written, DISPLAY read.
    The operand of a clause whose item statements store into takes its use from the clause's `StoredOperand`: FILE STATUS and CRT STATUS
    written, RELATIVE KEY, RECORD DEPENDING ON, CONTROL and CURSOR modified; a screen item's TO written and USING modified, FROM read.
    The items an ACCEPT or DISPLAY screen statement transfers are its implicit operands (`IBoundImplicitOperands`): the screen's
    description writes them, so the pairing check asks no occurrence of them in the statement.
- **The transfer kind and the verb are one fact.** An occurrence carries its statement's verb as written (`SymbolOccurrence.Verb`:
  `PERFORM`, `GO`, `ALTER`, `SORT`, `CALL`, `READ`, ...), which is the transfer kind of a procedure reference and the verb of a
  file or program reference; no enum of transfers is kept beside it.
- **The references no ordinary name slot writes.**
  - *The program-name literal: a CALL or CANCEL literal-1 is a reference slot.* At COBOL-85 every CALL names its
    program by literal-1 or an identifier (§1985:X.5.2.3 SR1, §1985:X.5.3.3 SR1: "Literal-1 must be a nonnumeric literal"; §2023:14.9.4.3 SR2,
    §2023:14.9.5.3 SR2), so the literal is the reference the CALL graph is made of. The grammar declares it: `callTarget` and `cancelTarget`
    write `litProgramName1=literal` before `sendingOperand`, a `lit` label (a literal that names a symbol). `CallTargetResolver.RecordProgramName` records the occurrence at the literal of the entry of the program
    the name reaches by the scope of a program-name (§2023:8.4.6.3 SR1, SR2, SR3: `ProgramNameVisibility.ReachedFrom`: arms 1 to 3
    are `ProgramNameScope.ArmReaching`, the one spelling of the rule the run-time resolver and the AS NESTED table also ask, with the COMMON
    exception, and arm 4 is an outermost unit of the compilation group; `ListingCallGraphTests` checks every arm). A method contains no program
    and is contained in none, so its binders carry arm 4 alone. Where the group defines none, the occurrence is of the group's
    one entry of class `ExternalProgram` of that externalized name, declared nowhere, so with no `Defined`
    reference and never flagged unreferenced: a program called and not defined here is a target the
    reader of the listing needs by name. A literal a constant-name spells (§2023:13.10.3 SR2)
    is written as that constant's reference, which owns the position: its edge is not drawn (one occurrence per written position
    is the table's invariant).
  - *The registers.* A reference to LINAGE-COUNTER, LINE-COUNTER or PAGE-COUNTER records an occurrence where the one resolution of a
    counter answers its file or report (`CounterResolver.LinageFileOf`, `ReportOf`). The register's entry (class `SpecialRegister`) is made
    at its first reference (`EntryStore.Register`), one per register of each file or report, so a register the program never names is no
    symbol. It belongs to the element that describes the file or report, and stands at the LINAGE clause (§2023:13.18.34.4 GR7) or the
    report description entry. The receiving PAGE-COUNTER's place is linked, so a store into it is written or modified. EXCEPTION-OBJECT
    has one entry in the group (class `PredefinedObject`) at no position, since the standard describes it.
  - *Clause operands and end markers.* The type-name of a TYPE clause and of a restricted data-pointer, and
    the prototype-name of a restricted program-pointer or function-pointer, record where the name is resolved, at the position the entry's
    clause keeps (`WrittenTypeClause.TypeNameAt`, `WrittenUsageClause.RestrictionAt`); a REDEFINES clause's data-name-2 when
    `LinkRedefinitionsPass` links it (`SymbolTable.RecordRedefinition`). A report group's control operand records whichever
    arm answers its level. An end marker is a reference to the name it repeats (§2023:10.7.3). A record-key-name
    (class `RecordKeyName`) is defined by its SOURCE phrase, and READ, START and COLLATING SEQUENCE OF refer to it.
  - *Method-names and property-names.* `ObjectClassNames.DeclareMethod` enters a METHOD-ID's name (class `Method`), which its END METHOD
    marker refers to; the GET and the SET PROPERTY method of one property-name share one entry (class `Property`), made by the first and
    referred to by the other. `RecordMethod` records literal-1 of an INVOKE statement or inline invocation where `MethodSearchBinder` has
    selected the method; the property-name of an object property is a reference to its property-specifier; the property of a PROPERTY clause is its data
    item's entry. A method of BASE or of an imported class is entered at no position by its first reference. A method-name that is only known
    when the statement runs (a universal object reference, an identifier that holds the name) refers to nothing, and a statement can
    activate a method through the prototype or method it implements or overrides, so `CrossReferenceBuilder` flags no method or property
    as unreferenced, nor a data item with a PROPERTY clause.
  - *The words of the REPOSITORY paragraph.* One rule for every specifier (§2023:12.3.8.2): the word it declares is an entry at that word, a
    reference in the specifier's scope is to that entry, and the word is itself a reference to the definition it names, when the group or an
    imported unit has an entry for it. So a word with another externalized name (`CLASS BOXY AS "BOX"`) is listed as it is written, and the row of
    the class shows each paragraph that names it. `PrototypeNames` does it for programs and functions, `ObjectClassNames.DeclareSpecifier` and
    `RecordSpecifiers` for classes, interfaces and properties. A property-specifier refers to a definition only when one class or interface of
    the paragraph has the property (§2023:12.3.8.3 SR16), for the word means the property of whichever object a reference names. Inside a
    definition its own name is the definition's (§2023:12.3.8.3 SR5, SR8, SR11, SR15).
  - *Parameterized classes and interfaces.* `ObjectClassNames.DeclareParameterized` enters the definition's own name and its parameter-names,
    and records each word of the definition that names a parameter before any expansion binds the text with the actual parameter at that
    position. An expansion's entry stands at the specifier that asks for it (`SourceMap.NameOf`), and `RecordExpands` records the EXPANDS
    phrase's target and actual parameters once every specifier has its answer. Every expansion binds the one text of the definition, so what
    the definition declares inside it is entered once for each expansion, with the data map's facts of each, and the snapshot marks each entry of a
    later expansion with the first one's (`SymbolEntry.Repeats`). The cross-reference lists the word once, with the references through every
    expansion. An occurrence is keyed by the position it is written at: a reference inside the definition whose meaning depends on the
    actual parameter (an INVOKE through an object described with a parameter-name) is listed as the first expansion resolves it.
  - *An operand measured in an open description.* `LENGTH OF` and `BYTE-LENGTH OF` can name an item that is not declared yet: one that a TYPE or
    SAME AS clause supplies from a description still open, or a level-66 item of the record being described. `ConstantLengthOperand` keeps
    the operand and records the reference when the unit's descriptions are complete.
  - *A question asked ahead of the statement records nothing.* The storage-claim pass resolves the operands of statements before they
    bind; an occurrence it recorded would stand before the statement's mark, and the statement's store would be listed as a read.
- **Cost.** The table's entries exist for every compilation (they are the binder's one store of names). What only a
  listing needs is gated: the finished snapshot by `EditionContext.RecordsSymbols` and `RecordsNames` (section 6.6), the occurrences
  and place links by `EditionContext.RecordsReferences`, so a compilation without a listing allocates nothing more.
- **Name slots and their labels.**
  - *Name slots come from the grammar, the one source of truth.* A SLOT is an element where the
    programmer writes a name: a reference to `cobolWord` or `reservedGatedWord`, a reference to a NAME RULE, or a
    token that is an alternative of such an element in the same block (the `INTEGERLIT` of `procedureName`: a
    paragraph-name or section-name may be written as digits). A NAME RULE is a rule each of whose
    paths through it crosses exactly one slot and nothing else: `fileName`, `className`, `reportName`, `cdName`, ...
    The set of name rules is the CLOSURE computed from the ATN, starting from `cobolWord` and `reservedGatedWord`:
    a rule joins it when every path from its start state to its stop state crosses exactly one transition into the set
    (or one alternative-of-a-slot token). A REFERENCE RULE is a
    rule, not a name rule, some path of which BEGINS with a direct slot (a transition into a name rule or an
    alternative-of-a-slot token), its head: `procedureName` (`(refCobolWord1=cobolWord | refIntegerlit1=INTEGERLIT |
    refReservedGatedWord1=reservedGatedWord) ((OF | IN) (qualCobolWord1=cobolWord | ...))?`) and
    `dataReference` (its `cobolWord` alternative; the LINAGE-COUNTER, LINE-COUNTER and PAGE-COUNTER alternatives begin with the register's token, which
    no label marks: the occurrence check demands the register's occurrence at that token). "Begins" counts a
    direct slot only, so a rule whose paths begin with a transition into a reference rule (`recordName : dataReference`)
    is not one: the closure does not climb to the statements.
  - *The label's PREFIX classifies the slot*: `ref` (a reference: one
    occurrence), `qual` (a qualifier, part of the enclosing reference's occurrence), `def` (a definition: one `Defined`
    entry), `lit` (a literal that names a symbol), `nn` (a word that names nothing the program declares: an implementor-name, a
    compiler-directive word), or `name` inside a name rule's own body, which defers the
    class to each USE of the rule (`READ refFileName1=fileName`, the SELECT entry's `defFileName1=fileName`). **A label on the transition
    into a REFERENCE RULE classifies that occurrence's head slot:** `sectionName` and
    `paragraphName` write `defProcedureName1=procedureName`, which makes the header's word a `def`, while `PERFORM
    refProcedureName1=procedureName` makes it a `ref`; the use-site prefix overrides only an inner `ref` head, and the
    inner `qual` and `nn` labels stay what they are, so a header can never be read as a reference. **Every label is
    unique within its rule**, one form of label, `GrammarSource.LabelPattern` (`tests/_shared/GrammarSource.cs`): a prefix, a
    capitalized name and an ordinal. The labels add context fields and change no parse.
  - *`GrammarNameSlotDriftTests`* (Unit, `Listing/`, over `GrammarNameSlots`) counts the slots of
    the generated parser's ATN and demands one classified label per slot; a label of another form classifies nothing. A test that reads the
    grammar's shape from its text reads it through `GrammarSource.Read`, which removes the labels.
  - *An alternative of a slot* is a one-element alternative of a block one of whose other alternatives is one
    transition into a name rule. Many name nothing (`FILLER` beside `cobolWord` in `dataName`, the class names `NUMERIC`
    and `ALPHABETIC` beside a class-name, the literal kinds beside a constant-name), so such a slot is
    labelled `nn` even inside a name rule's own body.
  - *Labels are `=`, never `+=`.* A list label is a `List` allocated in every context instance of every parse; a plain
    label is one field. For an element in a loop, the occurrence check reads
    the earlier iterations' nodes by the child's ATN state (`RuleContext.invokingState`), which the field's own node names.
  - *Where the class depends on resolution*: four kinds of slot can hold either a declared name or a word of the
    implementor or the standard, and are labelled `ref`: `functionName`'s `cobolWord` (a user-defined function or an
    intrinsic), `raisingTarget`'s (an exception-name, a class or an interface), `assignTarget`'s (a device-name or a
    data-name) and RERUN ON's (a file-name or an implementor-name). The occurrence check counts an occurrence there only when the
    word identified a symbol.
- **The occurrence check**, `ReferenceOccurrenceDriftTests` (Unit, `Listing/`):
  - *Completeness, independent of path:* it binds every program of its corpus, walks its parse tree, and for every name-slot node reads its class from the label that holds it: each
    `ref` or `lit` node has EXACTLY one occurrence at its first-token position, each `def` node is an entry (a
    section or paragraph header included, through its use-site `def` label), each `nn` node none of its own. A resolve path that reaches a symbol without the table,
    or a position recorded wrongly, is found whatever the path. An occurrence is admitted at a `qual` label (a qualifier of a register or of an object property, an alphabet-name after IN), at the
    word a REPOSITORY specifier declares, and, for a constant-name, wherever its word stands in the place of a literal (§2023:13.10.3 SR2). A
    constant-name in a picture character-string is asked for by the check itself, for the grammar reads the string as one token. The check has no
    exemption list.
  - *Pairing:* every store position `StorePositionsOf` reports for a written operand pairs with exactly one occurrence,
    so a binder that rebuilds a linked place by value is found.
  - *The corpus* is the NIST programs at COBOL-85 and the conformance-suite programs of
    `tests/WiseOwl.Cobol.Tests.Unit/Listing/occurrence-corpus.tsv` at 2002, 2014 and 2023, each in the reference format its case block is
    written in, every slot of the screen section and of the screen statements among them.
  - *What it cannot ask* is a form its grammar labels do not describe: a keyword argument of a function (`CONVERT (X ANY HEX)`), a class
    word of a partial expression (`WHEN NUMERIC`) and a code-name of an ALPHABET clause are parsed as names; a method literal of a universal
    object reference names no method; VALIDATE, INSPECT and the communication statements store into items the statement does not write; a
    second expansion's stores pair with the first one's occurrences.
  - *`ListingCrossReferenceTests`* holds planted programs, each reference's
    line, column, symbol and use written from the source text.

#### 6.7.2 The mechanism

The guarantee is section 6.7.1's two halves: the name tables live behind `SymbolTable` (the
ownership rules), and the name slots come from the grammar. No list of tables or resolve paths is the guarantee, since a list can be
incomplete. The name classes are `NameClass`'s members (src/WiseOwl.Cobol.Compiler/Symbols/SymbolTableSnapshot.cs). A table
keyed by something that is no COBOL user word (intrinsic function names, implementor-names, clause keywords, CLR type
names, C# expression text) is keyed by a type of its own. The front end's own name
tables (compilation variables of `>>DEFINE`, the `>>COBOL-WORDS` map) are text-stage names, not program symbols, and
are outside the cross-reference.

The probes (`ReferenceResolver.Probe`, `ProbeDeclaration`, `DescribesOwnItem`) are why the recording is gated on
`report`, not on reaching `Identify`: a statement that probes an operand and then resolves it would otherwise record it
twice. They classify before the real resolution, through `Identify` with `report: false`, and the real resolution
records. One occurrence is made per written position, so a double record cannot happen.

### 6.8 Statistics and verb counts

Lines by kind and by file (source, comment, blank, omitted, copied, suppressed), programs, statements, diagnostics by
severity, and VBREF: each verb as written, its count and every listing line. Verbs come from the parse tree
(`SourceUnitFacts`), so they are counted as the programmer wrote them (not as the binder desugared them) and exist on a
failed bind. No timings: they make two listings of one source differ for no reader's benefit.

The model is `ListingStatistics(Lines, Files, Diagnostics, Parse, Names)`, built by `StatisticsSectionBuilder` from the
finished lines and the diagnostics the compilation reported:
- `ListingLineCounts(Lines, Kinds, Omitted, Copied, Unlisted)` for the whole listing and for each file (`ListingFileStatistics`,
  in the order of the files; a library text copied twice counts each copy). `Kinds` holds EVERY `ListingLineKind`, a zero
  included, in enum order, so a kind added to the enum is counted with no change here; "not listed" is `Unlisted`, a line
  the source section does not print (`ListingLine.Printing` not `Printed`, section 4.5): one `ListingVisibility` did not list (a
  LISTING directive or COPY SUPPRESS), or a further comment-entry line of a replaced DATE-COMPILED paragraph.
- `Diagnostics`: every `ListingSeverity`, counted from every diagnostic reported, whether or not the diagnostics section is
  asked for.
- `Parse` (`ListingParseStatistics(Programs, Statements, Verbs)`), null when the source was not parsed. It is read off the
  tree the parse built, recovered or not; after a recovery (`ListingHeader.Parse` is `Recovered`, section 6.1) the recovery
  may have skipped statements, even every statement after the error, so the counts are of what it kept, and the text says so
  under `STATEMENTS`. The verbs and
  statements are `SourceUnitFacts.Statements`: each node of the grammar's `statement` rule the parse built, a statement nested
  in another included (the MOVE of `IF A MOVE B TO C END-IF` is a statement of its own); a recovered node that consumed no
  token is none. A statement's verb is its first word in upper case (`GO` of GO TO, `NEXT` of NEXT SENTENCE): the verb as
  written, never as the binder desugars it. Each `ListingVerb` holds its count and the listing line each of its statements
  begins on, placed through the one index (`ListingLineIndex.Of`), in listing order, one entry per statement; the verbs are in
  the ordinal order of their words.
- `Names` (`ListingNameStatistics(Names, Kinds, Unreferenced, References, Uses)`): the symbols of the cross-reference by
  `ListingSymbolKind`, those never referenced, and the references by `ListingUse`, definitions left out. They are counted from the
  finished cross-reference (`StatisticsSectionBuilder.NamesOf`), so they are null when the listing holds none: recording the references
  costs the bind, and the statistics alone do not ask for it.
- The text prints the kinds that have lines, each file's counts, the programs, statements and diagnostics, the names and references, then the verbs
  (IBM's VBREF): `VERB  COUNT  LINES` (`StatisticsText.Rows`).

### 6.9 COBOL to object-code map (backend-neutral; owner decision)

The owner decision: "It also makes no sense to link to C# code when we switch to the IL generation." No section,
renderer, link or schema field names, reads or points into generated source (`.g.cs`) or any Roslyn type. The map is
read from what every backend produces, the ASSEMBLY and its PORTABLE PDB:

- **Source of truth.** `ObjectCodeMapReader` (Compiler, `Listing/`) opens the produced assembly and its PDB with
  `System.Reflection.Metadata` (`MetadataReader`, `MethodDebugInformation.GetSequencePoints`, `MethodBodyBlock`). For
  each method it reads the sequence points: a document (a COBOL source or library text), a start and end line and
  column, and an IL offset; and the body's exception-handling clauses (`MethodBodyBlock.ExceptionRegions`, ECMA-335
  II.25.4.6), read beside the IL, since they are as much the method's object code as its instructions. Each COBOL statement's listing line is placed through its source position by the one line
  index (section 4.1); its object code is the method (its metadata token and name) and the IL offset range from its
  sequence point to the next. A copybook copied twice into one method gives two statements at one file position; they
  pair with that position's sequence points in IL order, which is statement order.
- **Every back end emits sequence points at COBOL statement granularity.** The Roslyn
  backend writes, inside the backend and nowhere else, a `#line (startLine, startColumn) - (endLine, endColumn) "file"`
  directive before each COBOL statement's C# and `#line hidden` before scaffolding, from `BoundStatement.Span`,
  and emits a portable PDB beside the assembly (`<out>.pdb`, `DebugInformationFormat.PortablePdb`,
  deterministic like the assembly). The CIL back ends emit the same sequence points natively, a statement's first spanning
  the statement and each later one (its code after a statement nested in it) spanning its verb: every back end reads the two
  ends from `StatementSpan.PointEnd` and `StatementSpan.ResumedPointEnd`. A statement's first point is at its first code,
  which follows its nested statements' when its code begins with theirs (a PERFORM WITH TEST AFTER's test), and a label
  carries none; a loop's test and step are code of its header and carry what the C# backend's header line carries: the
  statement's point when the header is its first code since that point, else a hidden point. A .NET debugger then steps
  through COBOL source under any back end.
- **Coverage.** For every executable statement the parse built, the PDB holds a visible sequence point at the statement's
  COBOL position, and every visible point is at a statement's position, under any back end. The statements the standard
  gives no code (CONTINUE, EXIT, USE, NEXT SENTENCE) and statements the backend proves unreachable or constant carry none.
- **The IL listing (IBM's LIST), decided: provided, off by default.** With `--listing-sections object-code` the listing
  prints, under each statement, its IL instructions decoded from the method body with `System.Reflection.Metadata` (one
  decoder, `IlDisassembler`, opcodes and resolved member and type operands). It is the true object code under every
  back end, and like IBM's LIST it is long, so it is on request only: not in `standard`, and in `all`.
- **The listing is backend-neutral.** The built `WiseOwl.Cobol.Listing`
  assembly references no `Microsoft.CodeAnalysis*` assembly, and the documents of the `WiseOwl.Cobol.Compiler.Listing`
  namespace in the Compiler (the builder) reference no type from `Microsoft.CodeAnalysis*` or `WiseOwl.Cobol.Backend.CSharp*`
  and contain no `.g.cs` path. It holds because backend diagnostics reach the
  builder as the front end's `Diagnostic`, which is the seam's own diagnostic type (section 6.3). The Roslyn backend's `#line` writing lives in
  `WiseOwl.Cobol.Backend.CSharp`, behind the seam; the listing never sees it.

- **Where a statement is written is a fact of the bound tree.** The back end has no line map: the seam keeps the front end's
  from it (`BoundCompilation` carries
  no parse context), and the end of a statement is not in `BoundStatement.At`. So `StatementBinder.BindStatement`, the one
  funnel every statement passes through, stamps `BoundStatement.Span` (`StatementSpan`: the physical file, the 1-based line and
  column of the first character, of the position after the last, and of the position after the verb) on the OUTERMOST node it
  returns, from the statement's own first and last tokens through the one resultant-to-physical mapping. Read from `s.Start`, not
  from the node's `At`: a wrapper the funnel adds after the verb binder (`BoundActivationSite`) has no `At`.
  A node the binder synthesised and a statement of a
  skeleton read from the repository have no span; every back end reads the same span.
- **One sequence point per statement, and no other.** A `#line` before each statement's C# would map
  every following line by line delta, so a statement compiled to several lines, two statements on one line and a lambda's body
  would give points at columns no statement begins at, and a debugger would stop several times on one statement. `CSharpDirectiveWriter` therefore
  writes `#line hidden` once after the file's header (`HideUnmappedLines`) and, while a statement
  is open (`BeginStatement` to `EndStatement`), writes the span form `#line (line, column) - (endLine,
  endColumn) offset "file"` only before the statement's first line whose code Roslyn gives a sequence point in an optimized build
  (`CSharpDirectiveWriter.FirstSequencePoint`, answered as Roslyn's parser answers it: by `LexicalLine`, the keyword a line begins with, the close of its header, the first semicolon outside a string, a declaration's initializer, for the shapes the emitters write, and by Roslyn's own parser for any other line (`CSharpDirectiveWriterTests` holds the two equal on every shape and on real programs' generated source): an expression statement, a jump, an if, while, switch, lock or
  using header, a for statement's declaration, a declaration whose initializer is not a constant; a line that continues a
  statement an earlier line began, `else if (...)`, `else x = y;`, a catch clause, `} while (...);`, a switch section, parsed inside
  the head that makes it a statement and read as that clause, `CSharpDirectiveWriter.Continuation`), with `offset` the column that code
  starts at; whatever follows that code on the line (a second statement, the body of a lambda, an arm of a switch
  expression) is moved onto a hidden line of its own; every other line is hidden. A statement nested in another maps its own
  first line; the enclosing statement's next code after it (an inline PERFORM's step and test after its body) takes ONE more
  point at the same position, spanning only the verb, so that code is the PERFORM's and not the nested ADD's.
  That code is often on a line the line alone does not show to be code: an EVALUATE's second WHEN is an `else if (...)`
  after the first WHEN's body; and
  the brace that ends a try, catch, finally, lock or using block is a point of an optimized build (the leave, the release, the
  dispose) that no reading of the line `}` can tell from an if's. The continuation reading takes the first; the writer keeps the
  blocks its lines opened (`CSharpDirectiveWriter.ClosingPoint`) for the second. Both are held to what Roslyn writes, read back from a PDB
  of its own compilation (`CSharpDirectiveWriterTests`), and the EVALUATE on a real compilation (`ListingObjectCodeTests`).
  A local declared with a constant (an ON SIZE ERROR flag, a PERFORM n TIMES's count) is code that is not certain: an
  optimized build drops the store when nothing reads the local, and its point with it; when the build keeps it, the store is
  code before the statement's first certain point, and unmapped it would fall into the range of the statement before.
  Roslyn keeps one sequence point per IL offset, the last one written, so the writer gives such a line
  (`CSharpDirectiveWriter.PointOf`, `LinePoint.Droppable`) the statement's span too, and again the statement's next line that certainly carries
  a point: if the store was dropped, the second point stands alone at the same offset; if it was kept, both stand. At the statement's
  end the writer settles the pair (`CSharpDirectiveWriter.Settle`): when it can show the store kept (`CSharpDirectiveWriter.Kept`, which settles a local no line reads without a parse, `LexicalLine.MayBeRead`: the local is read, and
  used where the evaluation stack cannot carry it, inside a try, catch or finally block, a lambda or local function, an if's body or
  a switch section, or a loop, or passed by reference; Roslyn drops a store only of a local nothing reads or one it keeps on the
  stack), the second directive becomes `#line hidden` and a debugger stops once. When it cannot show it, both points stay and a
  debugger stops twice on that statement, at its span, the price of never giving its first code to the statement before it. The writer's reading is held to Roslyn's PDB on each shape (kept
  and shown, kept and not shown, dropped, after a nested statement), and the ADD and CALL on a real compilation
  (`ListingObjectCodeTests.AStatementsFlagStore_IsInItsOwnRange_NotThePreviousStatements`). The file in a directive is named by the one decider
  `SourceDocuments.NameOf`, relative to the document root (next item); a path holding a quotation mark or a line end, which a
  directive cannot spell, keeps its points under the name with each replaced by `_`.
- **The PDB** is written in the same emit as the assembly, to a temporary of its own renamed after the
  assembly (`OutputFileProtocol`), portable and deterministic, named in the assembly by its file name alone so the assembly's
  bytes do not depend on its directory. It names each source document RELATIVE to the main source's directory with
  '/' (`BackendOptions.DocumentRoot`, which the driver sets from `SourceDocuments.RootOf`; `SourceDocuments.NameOf`): the PE names its PDB by a hash of the
  PDB's content, so with full paths identical source compiled in two directories would make two different assemblies
  (`RepositoryReaderTests.TwoCompilesOfOneGroup_WriteByteIdenticalModules`, the expansion assembly's
  determinism across groups and directories). Every reader resolves a name against the same root by the one decider
  (`SourceDocuments.PathOf`): the listing's map reader, a backend diagnostic, the tests; a debugger finds the
  files from the main source's directory (or its source search path). An expansion's own compilation writes its text under the
  expansion's name in a folder of its own (`ExpansionAssemblies.Write`), so its document name is a function of the expansion too; `BackendOptions.EmitPdb` (true by default) decides it, and it is in
  `BackendArtifact.OutputFiles`, so the compiled-program cache keeps it beside the assembly. It is written for every compilation
  (it is the debugger's), and read only for a listing that asks (section 9).
- **What compiles to no code has no range.** CONTINUE, a plain EXIT, a USE statement, a NEXT SENTENCE at a sentence's end, a
  statement the backend drops because no execution reaches it, a CORRESPONDING statement with no pair, and an IF, EVALUATE or
  inline PERFORM whose condition the C# compiler folds to a constant (`if (4L == 4L)`) compile to no IL of their own, so they have
  no point and no range. The map is the truth of the assembly.
- **The model.** `ListingObjectCodeMap(Assembly, Methods, Ranges)`, `ListingMethod(Id, Token, Type, Name, CodeSize, Regions)`,
  `ListingObjectRange(Line, Column, Method, Start, End, Instructions, ...)`, `ListingInstruction(Offset, OpCode, Operand)`. Two
  sections, as section 8's word list has them: `object-map` (`ListingSection.ObjectMap`, the ranges) and `object-code`
  (`ListingSection.ObjectCode`, the ranges with their instructions); both in `all`, neither in `standard` (section 13 item 1).
  `ObjectCodeMapReader` reads the methods and every visible sequence point with its stretch (to the method's next visible point:
  a hidden point, the code the backend writes between statements, does not end one), `IlDisassembler` decodes the stretch (the
  instruction set is the runtime's own table, `System.Reflection.Emit.OpCodes`; operands named by `MetadataNames`, ECMA-335's
  `Type::Member`), and `ObjectCodeMapBuilder` places each point on its listing line. Each method's exception-handling clauses ride the method,
  each stretch the lines it prints among its instructions: the next item. A copybook copied twice: the points of one
  position are told apart by their span (a statement's first point spans the statement, its later ones only the verb), the first
  points paired in compiled order with the listing lines of that position in listing order, each later point going with the first
  point before it. A statement can hold two first points (the previous item), and each copy compiles
  to the same code, so when the first points divide evenly among the lines each line takes an equal share in order; when they do
  not, the k-th first point goes to the k-th line and every later one to the last. The text
  is `ObjectCodeText.MapRows` and `ObjectCodeText.CodeRows`.
- **Exception-handling regions.** The owner decision: the listing shows the `try`, `catch` and `finally` blocks as IL source code
  does. ECMA-335 II.25.4.6 places a body's exception-handling clauses in the
  same method body, and without them a `leave`, `endfinally`, `endfilter` or `rethrow` stands with no protected block around it.
  - *Read once, by the reader of the IL.* `ObjectCodeMapReader.Read` reads `MethodBodyBlock.ExceptionRegions` beside the IL into
    `ListingMethod.Regions`: one `ListingExceptionRegion(Kind, TryStart, TryEnd, HandlerStart, HandlerEnd, FilterStart, CatchType)`
    per clause in the body's order (`ListingRegionKind`: `Catch`, `Filter`, `Finally`, `Fault`; an end is the offset after the block;
    `FilterStart` only for a filter, `CatchType` only for a catch). The catch type is named by `IlDisassembler.TokenName`, the one
    naming of a token, which the instructions' operands use too, so a catch names its type as `newobj` or `isinst` would. A kind the
    metadata reader does not know fails loudly. The clauses are read whenever the map is (they cost a few objects per method); only
    their placement among the instructions waits for `object-code`.
  - *Laid out once, by the builder.* The lines are ILDASM's (ECMA-335 II.19): `.try {` and `} // end .try` around a protected
    block, then each handler of the clauses that protect it: `catch <Type> {`, `finally {`, `fault {`, or a filter clause's
    `filter {`, `} // end filter` and `{ // handler`, each closed by `} // end handler`. `ExceptionRegionLayout.Marks` makes a body's
    BLOCKS (one protected block per distinct try range, which several clauses may share, as a C# `try` with two `catch` clauses
    does; each filter block, from its start to its handler; each handler) and walks them as the tree ECMA-335 I.12.4.2.7 makes them
    (two blocks are disjoint or one contains the other): at one offset every block ending there closes before any block starting
    there opens, the innermost closing first and the outermost opening first. Each line is a `ListingRegionMark(Offset, Boundary,
    Region, Depth)`: the boundary (`ListingRegionBoundary`), the clause (1-based in `ListingMethod.Regions`; for a shared block, the
    first clause protecting it) and the nesting depth. A body whose blocks overlap, or a block covering no IL, fails loudly.
  - *Placed in one stretch.* `ExceptionRegionLayout.Place` gives each line to the stretch whose code it bounds: a line that OPENS a
    block at offset X to the stretch holding X (`Start <= X < End`), before the instruction at X; a line that CLOSES a block at X to
    the stretch holding the block's last instruction (`Start < X <= End`), after it. So a block wholly inside one statement's code (a
    `finally` of an OPEN, the handlers of an ADD ON SIZE ERROR) opens and closes in that statement's stretch, and a block ending where
    the next statement's code begins closes under the statement whose code it ends. (A closing line at a stretch's end is never printed at the top of the NEXT statement's
    stretch, which would leave the first stretch's block unclosed and the next one starting with a close of nothing open.) A line no stretch owns
    that way (its code is before the method's first visible sequence point, or in a stretch the map leaves out because its position is
    in no file of the listing) prints in the method's next placed stretch before its first instruction, or after the last instruction
    of its last one, so every line prints exactly once. `ListingObjectRange.Regions` holds the stretch's lines in print order when the
    object-code section is asked for (null otherwise, as `Instructions` is), and `ListingObjectRange.Depth` the depth the method's
    earlier stretches' lines leave: the number of blocks containing the stretch's start whenever the stretch before it ends there.
  - *Printed by the renderers, decided by neither.* `ObjectCodeText.CodeLines` is the one merge of a stretch's instructions and its
    lines (each line before the first instruction at or after its offset, the rest after the last), giving each instruction the depth
    the lines before it leave (from the stretch's `Depth`; `ListingRegionBoundaries.Opens` is the one answer to which lines open a
    block), and `ObjectCodeText.RegionText` the one spelling of a line; the text listing indents a line two columns per level
    (`ObjectCodeText.RegionIndent`), the HTML page the same in its instruction table (a row of class `rg` per line).
  - *Witnesses.* `ExceptionRegionLayoutTests` (Unit, over hand-built clauses whose lines are written by hand from ECMA-335: nested
    regions, adjacent ones, three clauses sharing a block with a filter among them, a region inside a handler, overlap refused, the
    placement and depths, a block inside one stretch and one ending at a stretch boundary, the text rows) and
    `ListingExceptionRegionTests` (Conformance: a program whose OPEN compiles to a `finally`, whose ADD ON SIZE ERROR compiles to
    two nested protected blocks of two `catch` clauses each, and whose reference modification under `>>TURN EC-BOUND-REF-MOD
    CHECKING ON` compiles to a `filter` in a `finally`; each method's clauses are read in the test from the assembly with
    `System.Reflection.Metadata`, each line's depth from the blocks' containment, each line's stretch from the code it bounds, each
    stretch's depth from the blocks containing its start, and the text and HTML rows counted against them).
- **Backend diagnostics through COBOL positions.** A Roslyn diagnostic on a statement's mapped line carries the COBOL file, line
  and column. The mapped file is the directive's document name, relative to the document root, which
  no file of the listing is called and which names a file relative to the source's directory rather than the user's; so
  `RoslynBackend.Neutral` resolves it to the file's full path (`SourceDocuments.PathOf` against `BackendOptions.DocumentRoot`),
  and `DiagnosticSectionBuilder` finds a diagnostic's file by the name the compilation read it by or, failing that, by its full
  path (the listing's files by full path, which `ObjectCodeMapBuilder` reads too), so it is placed on its listing line
  (`BackendDiagnosticPlacementTests`: a source by its full path, a copybook in a sibling directory). One on a hidden line carries
  the generated file's position and is in the summary only (section 6.3).

### 6.10 DISPLAY directive output (2023)

Each `>>DISPLAY` transfer to the listing prints at its directive as `DISPLAY: <text>`, always listed (§2023:7.3.12.4
GR2), in the order the directives were processed (GR1).

### 6.11 Conformance flags

The edition flags (COBOL0903 obsolete, COBOL0902 removed under `--permissive`, COBOL2894 with `--flag-extensions`) are
diagnostics and print inline; the summary adds a table of flagged constructs by edition.

- **The flag is a fact on the diagnostic, stamped where it is raised.** A list of codes the listing keeps beside the catalog
  would not be the fact: a removed construct's verdict
  carries the code its registry row pins (`ConstructDialectStatus.DiagnosticCode`, a pre-band code for some rows).
  So the flag is a record, `EditionFlag(Kind, Construct, Description, Edition)`
  (`WiseOwl.Cobol.Editions`, `EditionFlagKind` Archaic, Obsolete, Removed, Extension), and `Diagnostic.Flag` carries it. It is made in two
  places only: `ConstructRegistry.VerdictAt`, the one verdict of a registry row at an edition (severity, code and flag; `Check` and
  `GateErrorCodeAt` read it, and the four front-end stages report through it, `DiagnosticBag.Report(EditionVerdict, ...)`, in their
  own words), and `EditionContext.Extension`, the §2023:4.2.10 seam. `EditionDiagnostic.Flag` carries it through either sink
  (`EditionContext.Report`, `BagSink.Report`). Every registry row at every edition on both
  axes carries the flag its row names, through `Check` and through the binder's records; every flaggable extension carries its
  row's flag at the edition compiled to. Only those funnels name a flag code. A flag added to either register is in the
  table by construction. A removal whose row pins a code of its own reports through `ConstructRegistry.VerdictAt` like any
  other: the MERGE in a SORT or MERGE procedure (row `merge-in-sort-merge-proc-removed-2023`, COBOL1572) reports its code,
  severity and flag, and is in the table (`ListingFlaggedConstructsTests.ARemovalWithAPinnedCode_IsInTheTable`). The reserved-word code COBOL0901 is the exception: the user-word rows pin it, but the reserved-word list
  reports it for every reserved word, so a word a later edition reserved, used as a user word under `--permissive`, is a
  removal that carries no flag.
- **"By edition" is the edition of the rule that flags it.** Archaic: the row's `ArchaicIn`; obsolete: its `ObsoleteIn`; removed:
  its `RemovedIn` (so a debugging line at `--std 2023` is a 2014 removal); an extension: the edition compiled to, whose standard
  does not define it (§2023:4.2.10, "to indicate use of a nonstandard extension in a compilation group"). Archaic (§2023:4.2.12)
  and obsolete (§2023:4.2.13) share COBOL0903 but are kinds of their own, each named by the list of the edition compiled to: the
  MOVE of QUOTE to a numeric item is archaic at 2002 and obsolete at 2014. The table orders the kinds archaic,
  obsolete, removed, extension. A removed construct is counted whatever its severity: strict, it is
  an error and still names the edition that removed it.
- **What is not a flagged construct.** A rule a later edition ADDED that `--permissive` relaxes (`EditionContext.Removed`'s
  documented-dialect-leniency callers, the 2023 EXTERNAL file-connector rules that take the removed-construct severity) reports under
  the rule's own code; it flags no construct of a register, and carries no flag. The
  MERGE placement rule is not such a rule: the registry names it (`merge-in-sort-merge-proc-removed-2023`, removed in 2023, pinning
  COBOL1572), so `VersionConformancePass` reports it through that row's `ConstructRegistry.VerdictAt` (code, severity and flag) and
  the table counts it (witness `BoundArmDiagnosticPositionTests.MergeInASortProcedure_At2023_IsAFlaggedRemovedConstruct`). The FLAG-85 and
  FLAG-NATIVE-ARITHMETIC directives' warnings flag a change of meaning the program asked to see, not a construct by edition; neither
  is in the table. The reserved-word check (COBOL0901) refuses a spelling, not a construct.
- **The model.** `ListingDiagnostic.Flag` (`ListingFlag`, `ListingFlagKind`, mapped by `DiagnosticSectionBuilder.FlagOf`, a switch
  `FlaggedConstructTests.TheFlagKindMap_IsTotal` holds total both ways) and `ListingDocument.FlaggedConstructs`
  (`ListingFlaggedConstruct(Edition, Kind, Construct, Description, Diagnostics)`), built once by
  `DiagnosticSectionBuilder.FlaggedConstructs` from the placed diagnostics, by edition, kind and construct, each naming its
  diagnostics in listing order. It is the diagnostics section's: empty when that section is not asked for. In the schema
  `flaggedConstructs` is required and `flag` optional.
- **Rendering.** `FlaggedConstructText` holds the words both renderers print: the title `FLAGGED CONSTRUCTS BY EDITION`, the headings,
  `KindWord`, `ConstructText` (the description, then the identifier) and `LinesText`; the text summary ends with the table
  (`FlaggedConstructText.Rows`, after the list; nothing when no diagnostic is a flag), and the HTML page's diagnostics section with
  the same table, each listing line a link to its diagnostic under its line.
- **Witnesses.** `FlaggedConstructTests` (Unit: the grouping and order over hand-built diagnostics, a flag code with no flag left out,
  the kind map, the text rows and their wrap, the page's rows and links),
  `JsonListingWriterTests` (the member in `EveryMember`) and `ListingFlaggedConstructsTests` (Conformance: one program at `--std 2023
  --permissive --flag-extensions` writing a construct of each kind in the front end and the binder; the table in the model, the text,
  the JSON and the page equals the one the source and the registers call for, and is exactly the diagnostics of the three codes).

## 7. The renderers

The renderers that walk sections, the text and the HTML one, visit the document through `IListingSectionVisitor<T>` (one method per
member of `ListingSection`, each returning the renderer's form of
one PRODUCED section) and its one dispatch, `ListingSectionVisitor.Visit`, a switch that throws on a member it does not know and
that `ListingSectionsTests.EverySection_IsVisitedByTheMethodOfItsName` calls for every member; a section added to the interface without its method in a renderer does not compile.
`TextListingRenderer.Sections` and `HtmlListingRenderer.Sections` both visit through it. The order and the titles are one table for both renderers, `ListingSections.Order` and `ListingSections.Title`, so the HTML page presents the
sections in the text listing's order by construction. The rows of each section of the text listing other than the source and the summary are a class of their own (`OptionsText`,
`ProgramMapText`, `StatisticsText`, ...), so a section added is a class added. The three renderers share no interface: the formats' one
table, `ListingOutput` (section 4.2), dispatches each format to its renderer in one switch that `ListingOutputTests` holds
total, and the JSON writer serializes the record and walks no section, so an interface implemented by three classes would be a second statement of that
switch, kept in step with it by nothing.

Every renderer WRITES as it renders (section 4.2's `ListingOutput.Write`): `TextListingRenderer.Write(document, request,
TextWriter)`, `HtmlListingRenderer.Write(document, request, TextWriter)` and `JsonListingWriter.Write(document, Stream)`. A
visitor method of the HTML renderer appends its section's markup to the writer; one of the text renderer returns its section's rows
lazily, read by the paginator as they are made.

### 7.1 Paginated text (`TextListingRenderer`)

UTF-8, LF line ends, a form feed (U+000C) before every page after the first. `PageLength` (default 60 lines including
the heading; 0 = no pagination, so only '/' and `>>PAGE` produce form feeds) and `PageWidth` (default 132, range 100 to
255; below 132 the margin columns are not printed). `PageComposer` turns rows into pages: a page break before a row with
`PageBreakBefore`, or when the page is full. A row wider than the page wraps onto `+` rows. Sections in order: options,
source with inline diagnostics, program map, data map, cross-reference, statistics and verbs, object-code map, object code,
diagnostic summary; each starts a page.
A page outside the source section has three heading lines (the identification line, the section's title, a blank
line) and no ruler, and names the first outermost program (section 6.1). A section asked for that could not be produced
prints its title and `Not produced: <reason>` (section 4.3). The pages are numbered through the whole listing.
`PageComposer.Compose(TextWriter, IEnumerable<ListingRow>, ...)` reads the rows as they are produced and writes each page
when it closes, so it holds one page of rows, never a section (`PageComposerTests.APage_IsWritten_BeforeTheRowsAfterItAreRead`); the
form feed before every page after the listing's first is its own. `ListingRow` is a value (a record struct), and an IL instruction's
row is one string, made indented, cut by `TextListingRenderer.Indented` only when it is wider than the page.

### 7.2 HTML (`HtmlListingRenderer`)

One self-contained file (inline CSS, a small inline script for collapse and filter, no external resource). Every name on
a source line links to its definition, and every definition lists its references as links; each diagnostic is anchored
on its line and listed in a summary panel that links to it; each inclusion is a collapsible block; suppressed and
omitted lines are present but collapsed and greyed; each statement opens its method, IL offset range and (when requested) IL
instructions beneath it. Links come from
each line's `ListingLine.Names` (built once from the reference occurrences, section 6.7.1) and the definitions' reference
lists from `ListingCrossReference`; the renderer joins nothing and computes nothing.

It is `HtmlListingRenderer` (`src/WiseOwl.Cobol.Listing/Html`, namespace `WiseOwl.Cobol.Listing.Html` in the `listing`
layer), `--listing-format html`, `BASE.lst.html`. Beside it stand the page's link vocabulary, `HtmlAnchors` (the element id of every
record the page anchors, and where a name's link leads), and the primitives every part writes with, `HtmlMarkup` (the escape, the
cell, link and number writers, the class names); the source section is `HtmlSourceSection`, and the stretch of object code it and
the object-code section both print is `HtmlObjectCodeBlock`. What the page holds:
- The identification (the compiler, the source, the edition, the instant, the outcome and the parse) and every file read with its
  digest; a bar of links to each section held, with the filter (text on a source line; only the lines with diagnostics) and the
  expand / collapse buttons, the page's one script. The bar is sticky, so every link target (a section heading, a line, a data
  item) scrolls to just below it: the style's `scroll-padding-top` reads `--navh`, which the script sets from the bar's rendered
  height whenever it resizes (it wraps to more lines as the window narrows).
- Each section the document holds, in `ListingSections.Order`, titled `ListingSections.Title`; a section asked for and not produced
  says `Not produced: <reason>` (section 4.3).
- The source section: every line of `ListingDocument.Lines` is a row (`id="L<n>"`) with its number, depth mark, marker
  (`TextListingRenderer.MarkerOf`), file line (`TextListingRenderer.FileLineColumn`: empty where it is the listing number, as
  in the text listing's section 6.2) and text (DATE-COMPILED's replacement in its place, as the text listing prints it);
  a `PageBreakBefore` line carries a rule on screen and `break-before: page` in print. Each inclusion that has lines is a `<details>`
  block (`id="I<n>"`) opened by the text listing's banner (`TextListingRenderer.Banner`), nested as the inclusions nest, collapsed
  when its COPY statement wrote SUPPRESS. Each run of consecutive lines of one inclusion that the text listing does not print
  (`ListingLine.Printing` not `Printed`, section 4.5: not listed, or a further DATE-COMPILED comment-entry line; or an omitted
  line) is a collapsed block whose summary says
  how many lines, why, and which (`HtmlSourceSection.HiddenReason`), its lines greyed: section 7.2's "present but collapsed and
  greyed" read for all three, since an omitted line, which the text listing prints marked 'X' (section 13 item 5), is the kind 7.2
  names. Inside a SUPPRESS block no run is made, the block itself being the collapse. A DISPLAY transfer stands outside any
  collapsed block (§2023:7.3.12.4 GR2: the transfer takes place "irrespective of whether it is suppressed by the LISTING
  directive"), where the text listing prints it whether or not it prints its line: a run of hidden lines ends at a line with a
  transfer, and a SUPPRESS block, which cannot end there, is closed before the transfer from its outermost SUPPRESS
  block in; the next line of the inclusion reopens it as its continuation (its banner and "(continued)", no second id). Under a line: its compiled text when a replacing action changed it ('R' rows), each
  diagnostic placed on it (`id="D<n>"`, `TextListingRenderer.DiagnosticText`) with the character its column names marked in the line's text
  (a supplementary-plane character one position), and each stretch of its object code (`ListingObjectRange`, by its `Line`) as a
  collapsed block naming its method and IL range, its instructions when the object-code section was asked for, with the
  method's exception-handling lines among them as `ObjectCodeText.CodeLines` merges them (section 6.9).
- The links between the model's own records: a margin to its data map entry, a data map or file map entry's line and the entries its
  facts name, the program map's first and last lines, the object-code map's lines and methods, each verb's lines, and the
  diagnostic summary to each diagnostic placed on a line. A link is written only to an element the page holds (a line, when the
  source section is held; an entry, when the data map is), so no link dangles. The facts an entry names are one statement for both
  renderers: `DataMapText.DetailParts` and `FileDetailParts` give each fact's words and each entry it names as a `DataMapPart`; the
  text prints `#<id>`, the page links it.
- ⛔ ONE SET OF WORDS. Every word the page shares with the text listing is the text listing's, read from
  the helper that prints it there, never typed a second time: the identification (`TextListingRenderer.CompilerText`,
  `EditionText`), a section not produced (`ListingSections.NotProduced`), the diagnostic rows (`DiagnosticText`, `CountsText`,
  `PlaceText`), the DISPLAY rows (`DisplayText`), the 'R' rows (`ReplacedMarker`), each table's headings (`ProgramMapText.Headings`,
  `OptionsText.Headings`, `DataMapText.ItemHeadings` and `FileHeadings`, `ObjectCodeText.MethodHeadings` and `RangeHeadings`,
  `StatisticsText.VerbHeadings`), the notes (`ProgramMapText.RecoveredNote`, `StatisticsText.RecoveredNote` and `NotParsedNote`,
  `ObjectCodeText.NoCodeNote`), the data and file map's numbers and words (`DataMapText.NumberText`, `LevelText`,
  `OrganizationText`, `AccessText`, `FlagWords`), the object code's (`ObjectCodeText.Token`, `RangeText`, `StretchText`; the
  disassembler's branch targets spell offsets through the same `Offset`), and the statistics' labels and counts (`StatisticsText`'s
  labels, `CountsText`, `DiagnosticCountsText`). Only the page's own form is its own: the diagnostic summary's and the file table's
  column headings, the DETAILS and ATTRIBUTES columns, the summaries of its collapsed blocks. The Unit assembly's
  `HtmlListingRendererTests.EveryWordThePageSharesWithTheText_IsTheTextListings` renders one document holding every section both
  ways and finds each shared word of the page in the text listing.
- The markup is well-formed XML as well as HTML (every element closed, the five XML characters escaped by the one
  `HtmlMarkup.Escape`, the script in a CDATA section), so the tests read the page with `XmlReader` and find each row by the
  id functions of `HtmlAnchors` (`LineId`, `DiagnosticId`, `InclusionId`, `DataItemId`, `FileEntryId`, `ProgramId`, `MethodId`,
  `SectionId`).

**Syntax colouring of the source, from the compiler's own reading (owner decision).** No published pattern grammar is used (the TextMate grammar
VS Code's COBOL extensions use, highlight.js's or Prism's `cobol`): the page loads nothing, a pattern guesses where the compiler
knows, and "the renderer joins nothing and computes nothing". So each `ListingLine` carries `Spans`, `ListingSpan(Column, Length,
Class)` in 1-based character positions of `Text`, in column order and never overlapping, made once by `SyntaxSpanBuilder`
(Compiler, `Listing/`) for the source section only; `ListingSpanClass` is the front end's `SourceTextClass`, mapped by the one
switch `ListingSpanClasses.Of`. The HTML renderer wraps each span in `<span class="s-<class>">` (`HtmlMarkup.SpanClass`,
the member's name in lower case) and the style colours every class for a light and a dark page; a diagnostic's marked column nests
inside its span; the text listing ignores the spans; the JSON carries them.
- **Two readers.** The token stream alone does not class a line: three kinds of text never reach
  the lexer, so they come from the reference format, which decides them: the fixed-form areas (`ReferenceFormatMap.RegionsAt`: the
  sequence number area, the indicator, the text past margin R), the whole program text of a comment line, a comment-entry line or a
  directive line (`KindAt`), and the inline comment or comment-entry the logical conversion discards from a line (`DiscardedAt`,
  section 4.4.1; §2023:6.5 GR3 replaces an inline comment by spaces before the lexer reads the text). The lexer's own skipped
  comments (a `*>` the text stages leave, COBOL-85's surviving floating indicator) are recorded by the lexer's comment rules
  (`CobolLexer.CommentStarts`, null without a listing).
- **The tokens are the listed pass's FINAL stream, classed by the parse that read them, at the edition in force.**
  `SourceTextClassifier` (Frontend, `Parsing/`; `FrontendResult.Listed.TextClasses`, built only when `RecordsListing`) classes each token after
  every retype (the §2023:8.9 reservation gate's, COBOL-WORDS', the debugging lines', the embedded blocks'): by its TYPE
  (`FixedClassOf`: the literals, the picture character-string, the separators and operators, the figurative ZERO_ARITH, the
  embedded block), refined by the rule that holds it (a `cobolWord` name slot is a user-defined word, a FUNCTION reference's name a
  function-name, a figurative constant's word and its ALL a figurative constant, a `levelNumber` a level-number, a digits
  procedure-name a user-defined word, a comment-entry's tokens comment-entry), and for a word read as a keyword by the edition's
  effective reserved words (`ReservedWordSet.Compose(group's COBOL-WORDS).RejectsAt(word, edition)`): reserved, else a context
  word. So a word §2002:8.9 reserves and the 1985 list does not, written as a name in a 1985 program, is the gate's `IDENTIFIER` in a
  name slot and is a user-defined word, and the same word read as a keyword at 2023 is reserved (`ListingSyntaxSpanTests`).
- **Placed through the one index.** Each classified stretch of the resultant text is cut at line ends and mapped through the line
  map's origin spans (`SourceLineMap.SpansAt`) to each physical line it came from, through `ListingLineIndex.Of(int, SourceOrigin)`
  (a token in the second copy of a copybook colours the second block; a continued literal colours both lines), and kept only where
  the written characters ARE the lexed ones: text a REPLACE or COPY REPLACING placed (a span with a layout of its own) or the text
  stages wrote (the period that closes an emptied comment-entry paragraph) stands at a place whose written text was not lexed.
  The units differ: a resultant column and the listed text's index are UTF-16 units, an origin span's
  source column a character position (a tab one, a supplementary-plane character one), and the reference format starts a new span at
  each unit that does not advance the position (the second unit of a surrogate pair, each space of a tab's expansion after the
  first). So a stretch is placed from the expanded index of its span's FIRST unit (`SyntaxSpanBuilder.StretchStart`: the position's
  expanded index plus the units before it on that line that map to the same position) one unit for one, which within a span is exact,
  and the stretches one token makes on one line are one piece. (Placing the stretch's END at its start position plus its unit count
  would drop everything after the first supplementary-plane character of a literal.)
- In the JSON, `spans` is required and never null.
- **A COPY or REPLACE statement's words come from the statement's own parse.** The text stages read the statement and take it out
  of the text, so no token holds its words. `StatementCursor`, through which both general formats are read, records each word it
  consumes and what it read it as (a word of the format, a name, a literal, a separator, or `PseudoText`: a character-string of an
  operand, which the compiler compares or places) when a listing asks; `TextStageTrace.Statements` keeps them with the statement's
  origins and inclusions, and `SyntaxSpanBuilder` places them by the rule that places the tokens.
- **Classes.** Every token type of the parser's vocabulary (the lexer's and the rewriters')
  is a fixed class or a word proved a keyword from the vocabulary; `ListingSpanClasses.Of` is total both ways; the style colours every class in both schemes.
  `HtmlSyntaxSpanTests` (Unit) and `ListingSyntaxSpanTests` (Conformance) are the witnesses.

Each stretch's instructions stand ONCE (a program's instructions are most of the page's rows): under its statement's line when the page holds that line, in the stretch's
collapsed block (`id="C<n>"`, `HtmlAnchors.RangeId`, n its 1-based place in `ListingObjectCodeMap.Ranges`), and the
object-code section's entry for the stretch keeps its line, its heading (a link to that block) and its source text; a stretch
whose line the page does not hold (no source section) shows its instructions in the object-code section. The text listing has one
copy too (the object-code section). `HtmlListingRendererTests.EachInstruction_StandsOnce_UnderItsLine_AndTheObjectCodeSectionLinksToIt`
holds both cases. The page is written as it is rendered (section 4.2): `Escape` writes the runs between the five markup characters
whole, and a number or an IL offset (`IlOffset`, the one spelling of `IL_xxxx`, a value that formats itself) is formatted into the
writer with no string of its own.
`HtmlListingRendererTests.EveryKindOfName_LinksToItsDefinition_AndItsRowListsItsReferencesAsLinks` reads
`ListingSymbolKind` off the enum, so every kind of name (and a name with no listed definition, which links to its row) is held to
the rule the day it exists, with each expected link computed from the document's own references. A link's address is made once for each symbol (`HtmlSourceSection.HrefOf`), never for each name
written, and a number or an element id is written without a string of its own (`HtmlMarkup.LineLink`).
Each reference on a source line (`ListingLine.Names`) links its WORD (the span that starts at its column) to the
line its symbol is defined on, or to the symbol's cross-reference row when the page does not hold that line
(`HtmlAnchors.NameHref`), so a link holds one span whole and links never nest when one reference is written inside another;
the cross-reference section (`id="Y<n>"`, `HtmlAnchors.SymbolId`) lists each symbol's references as links to their lines,
and the PERFORM and CALL graphs link both ends; a statement line's margin links each defining line. The words are the text
listing's (`CrossReferenceText`).

The CALL graph's FROM column is the source unit the line stands in: the program's symbol (`ListingEdge.From`), else, for a
unit that is no symbol of the cross-reference (a method, a function), the unit's own name (`ListingEdge.FromUnit`, the `ListingProgram.Name`
the line's program id selects), so a method's CALL or CANCEL never prints `-`.

### 7.3 JSON (`JsonListingWriter`) and its schema

- Serialized with a `System.Text.Json` source-generation context (`ListingJsonContext`): camelCase, enums as strings,
  nulls omitted, no reflection at run time; `RespectNullableAnnotations` (a null where the model has none is
  refused on reading); indented with LF line ends; enum values are the member names (`"PageEjectComment"`).
  The context is internal and is only the base of THE ONE CONTRACT, `ListingJson`
  (`ListingJson.Options`, `ListingJson.Document`), through which the writer, the reader and the schema generator all
  serialize. It adds three rules, each decided once: REQUIRED, a property whose value is never null is required
  (`ListingJson.IsRequired`, applied to the metadata by a resolver modifier; `RespectNullableAnnotations` alone refuses
  only an explicit null, so without it a document missing `header`, `lines` or a line's `text` would read with null in a non-nullable
  member), and the generator's `required` lists read the same flag; NO NULL ELEMENT, a list of the model never holds null
  (`[null]` in `files` is refused); ENUM VALUES ARE NAMES, one converter (made per model enum by one factory, the only
  reflection, once per enum type) writes and reads a member's name and refuses a number (`"kind": 42` would read as an
  undefined value). The compatibility policy makes an added enum value a MINOR change, so a reader of 1.0 must read a
  1.x document holding a value it does not know: in a document of a LATER minor than `CurrentSchemaVersion` such a name
  reads as `ListingJson.UnknownEnumValue` (-1, which no model enum's member has; the converter refuses an enum that
  defines it, and a document holding it is refused on writing, since its name is not known); in a document of this
  reader's minor or an earlier one the same name is invalid and refused. `JsonListingWriter.Write` writes the document;
  `JsonListingWriter.Read` is the policy's reader: it reads `schemaVersion` first (`ListingJson.MinorOf`, the one parser
  of `1.<minor>`, which refuses `1.x` and `1.01`) to choose the contract of the document's minor, ignores a property it
  does not know, refuses a property written twice, and refuses a document whose `$schema` is not
  `ListingDocument.SchemaUrn` or whose `schemaVersion` is absent or not of major 1.
- The schema is GENERATED from the model types by `JsonSchemaExporter` with the descriptions taken from the
  model's XML comments, and committed as `src/WiseOwl.Cobol.Listing/Json/listing-v1.schema.json`, an embedded resource.
  A drift test (`ListingJsonSchemaDriftTests`) regenerates it and fails on a difference: the schema cannot drift from the writer.
  `ListingJsonSchema.Generate(XDocument)` takes the XML documentation file the Listing project builds
  (`GenerateDocumentationFile`; with `TreatWarningsAsErrors` an undocumented public member, every enum member included, is
  a build error there), and refuses a property, type or enum value the file does not describe. A positional record's
  property is described by its `<param>` (the C# compiler writes no `P:` entry for it); an enum's description lists each
  value's meaning after the type's own. The exporter lists every constructor parameter as `required`; the generator
  replaces each object's `required` with the contract's required properties (`ListingJson.IsRequired`: never null, because
  the writer leaves a null out), and states each model enum as its members' names (the exporter cannot describe the
  contract's own converter). So a property ADDED in a later minor must
  be nullable (absent from older documents), which keeps it out of `required` and keeps every older document valid.
  `ListingJsonSchema.Committed()` returns the embedded file.
- `JsonListingWriter.Write(document, Stream)` serializes through the same contract straight to the stream and ends it with a
  line feed: the JSON text is never a string.
- The document carries `"$schema": "urn:wiseowl:cobol:listing:v1"` and `"schemaVersion": "1.<minor>"`.
- Diagnostics carry their citations as a field, a LIST, `citations`, of `ListingCitation(Edition,
  Locator, Rule)`: a message may cite several rules (`§2002:7.2.15.2 GR4` and a 1985 rule beside it), and keeping only the
  first would drop the rest. Each is read from the message by the one C# reader of the citation format
  `§<edition>:<locator>[ <rule>]`, `ListingCitation.Scan`, a port of `scripts/spec/citation.py`'s `scan`: a bare `§N` and
  a malformed citation are none. The two readers share one vectors file,
  `tests/WiseOwl.Cobol.Tests.Unit/Listing/citation-vectors.json` (each text's citations written by hand from the format's
  specification), held by `ListingCitationTests` and by `citation.py --self-test`; section 13 item 3 gives the reason.
- The schema version is `1.1`. The releases ship version 1 (`v1.0.0-preview.1` on), so it is frozen: a member or an enum value added
  to the model is a minor version, by the policy below.

**Versioning and compatibility policy.** The major version changes only when a property is removed, renamed, or changes
meaning; the minor version changes when a property or an enum value is added. Within a major version every addition is
optional, and a reader must ignore properties it does not know and accept an enum value it does not know in a
document of a later minor (`JsonListingWriter.Read` reads it as `ListingJson.UnknownEnumValue`). The compiler writes exactly one major version; a new
major version is announced in the release notes of the release that ships it, with the schema of the old major kept in
the repository for reference. The schema file name carries the major (`listing-v1.schema.json`, `listing-v2...`).

## 8. CLI surface

| Option | Meaning | Default |
|---|---|---|
| `--listing [on\|off]` | Produce a listing (bare `--listing` is on) | on at `--std 85`, off at 2002, 2014, 2023 |
| `--listing-format text\|html\|json` | A format to write; repeatable; implies `--listing on` | text |
| `--listing-output BASE` | Where: `BASE.lst`, `BASE.lst.html`, `BASE.lst.json`; `-` writes the one format requested to standard output | the output assembly's path without extension |
| `--listing-sections LIST` | Comma list of `source, diagnostics, options, programs, statistics, data-map, xref, object-map, object-code`, or `standard` or `all` | `standard` = source, diagnostics, options, programs, statistics |
| `--listing-page-length N` | Lines per page; 0 = unpaginated | 60 |
| `--listing-page-width N` | Columns, 100 to 255 | 132 |

Every value is validated in `Program.BuildParser` the way `--std` is (an argument error, never a COBOL diagnostic).
`--listing-format` takes one format per occurrence (`AllowMultipleArgumentsPerToken` off, so a following source
path is never taken for a format) and accepts `text`, `json` and `html`. A
validator on the root command applies `ListingRequest.FormatsProblem` to the two options together (`-` with two formats is
an argument error). With `-`, `RunCompile` writes the one format before the diagnostics; the
`>>DISPLAY` lines that go to standard output follow it there, so a JSON listing on standard output is followed by them
(DISPLAY UPON LISTING goes into the listing itself, so only UPON CONSOLE or SYSOUT follow it).
`RunCompile` prints no rendered string: it streams the format with section 4.2's character entry,
`ListingOutput.Write(format, document, request, Console.Out)`, through the process's one standard output writer. That writer's
encoding is `StandardStreams.EnsureUtf8`'s rule, set from `Main` for every line the command prints: on a
redirected handle a BOM-less UTF-8 writer, so standard output receives the bytes the format's file would hold (section 7.1's text
listing is UTF-8, a JSON text exchanged is UTF-8 by RFC 8259 section 8.1, and the page declares `charset="utf-8"`); on a Windows
console the console's wide-character interface, so a listing read there shows its characters as themselves whatever the console's
code page. The `>>DISPLAY` lines that follow are written through the same writer, so they follow the listing in order.
The listing's UTF-8 bytes are never written to `Console.OpenStandardOutput()`, past that
writer: a redirected `Console.Out` is UTF-8, and a Windows console whose standard output encoding `EnsureUtf8` set to UTF-16
would read such bytes as UTF-16 and show CJK characters for the whole listing. Two witnesses
hold the path, each run as a process: `ListingCliTests.ToStandardOutput_TheListingIsUtf8_AndTheDisplayLinesFollowIt` (redirected
under a cp437 console: UTF-8 with no byte order mark, the DISPLAY line after the listing) and
`WindowsConsoleDeviceTests.The_cobol_commands_listing_on_the_console_shows_its_characters_as_themselves` (on a cp437
pseudoconsole).
`Resolve` builds a `ListingRequest` on `CliOptions`; `RunCompile` passes it as `CompilerDriver.Options.Listing`. The
library default is null (no listing), so every caller that builds `Options` itself (the test suites, `check-batch`, an
expansion's own compilation in `ExpansionAssemblies`) does no listing work; the per-edition default is a CLI decision.
`check-batch` never writes a listing. `Options.Listing` decides what the build writes, never what a source means: it is an output selection, not a compile state.
`--listing-sections` takes one value, a comma list of section words, `standard` and `all` (each word trimmed, case
ignored, the union of the words), read by `ListingSections.TryParse`; an empty or unknown word is an argument error. Naming any
listing option asks for a listing at any edition.

## 9. Performance budget

- **No listing requested: no listing work, by structure.** The front end passes `TextStageTrace.None`;
  `SourceUnitFacts` is not collected; `EditionContext.RecordsSymbols` and `RecordsReferences` are false, so the
  symbol table holds no listing attributes, no use occurrences and no place copy; the PDB is read only when the object-code map is requested; the driver passes a null
  collector and the wrapper returns the body's result. The one fact recorded for every compilation is the line-kind
  array of section 4.4.1, one byte per physical line, written where the converter already decides the kind. With
  `Options.Listing = null`, no occurrence is recorded, no `ListingFacts` is built, no file is hashed
  (`CompilationInputs.FileDigests` empty) and the clock is not read. A recording call's ARGUMENTS are work too
  (`CopyProcessor.ExpandCopiesOneLevel` computes the COPY statement's last origin, a `LineOrigin` per statement, to pass
  to `BeginInclusion`), so every recording call into `TextStageTrace` is asked only when `TextStageTrace.Records` is true,
  and `TextStageTrace.None`'s recording methods THROW: a call site that forgets the question fails every compilation of a
  COPY statement without a listing.
- **Budgets, measured.** No listing: compile time within the run-to-run noise of the parent commit, and allocated bytes
  per compile no more than the parent's plus the line-kind arrays (one byte per physical line read), the
  name-slot label fields (one reference field per label in each parse-tree context of its rule, section 6.7.1), the
  backend's sequence points: a line directive pair per statement and the portable PDB (section 6.9), and the
  symbol table's entries: one entry and one identity-index slot per declared name (section 6.7.1). Standard text
  listing: at most 10 % over the no-listing compile. Every section in every format: at most 25 %.
- **Read in bytes.** The budget is decided by allocated bytes, which a loaded host does not change: `-- --allocations` of the benchmark
  project (`ListingAllocations`) prints them, and the README holds the table. The standard text listing is +3.5 to +5.4 % and every section in
  every format +19.1 to +23.9 %. An instruction's row of the object code has no string of its own (`RowText`), which `RowTextTests` holds.
- **The harness.** `tests/WiseOwl.Cobol.Benchmarks/Compile/CompileBenchmarks.cs` (BenchmarkDotNet, Release, run by
  `dotnet run -c Release --project tests/WiseOwl.Cobol.Benchmarks -- --filter *CompileBenchmarks*`) has the parameter
  `CompileBenchmarks.Listing` of type `CompileBenchmarks.ListingMode` (`None`, `Text`, `TextAndJson`, `All`), read by `CompileBenchmarks.Setup` into the
  `CompilerDriver.Options` of `CompileBenchmarks.FullCompile` and `CompileBenchmarks.FrontEndAndBind`; the
  `[MemoryDiagnoser]` is the class's (`BenchmarkConfig`). Its corpus is the three largest NIST sources (IX113A, NC105A, NC218A) and
  the most COPY-heavy (SM201A), and its witness checks that `Text` wrote a listing
  of every source line and `None` wrote none.

## 10. Test plan

Expected values come from the standard's rules, from the input files themselves, and from the schema; never from a
captured listing.

1. **1985 minimum (`tests/WiseOwl.Cobol.Tests.Conformance/Listing/Listing1985Tests.cs`).** Each test compiles a small
   program at `--std 85` and asserts on the model and on the rendered text. The Conformance assembly cannot set
   the internal `CompilationInputs.CompileClock`, so the instant is the one the listing records, and the test proves it is
   the compilation's: it lies between two clock readings taken around the compile, and the heading, the DATE-COMPILED row
   and the program's WHEN-COMPILED (§1989:A.2.46.3 RV1's 21 positions, computed from it) all denote it:
   - every physical line of the source and of each copybook appears once per inclusion, its text equal to the file's
     own line (§1985:IV.7.1, §1985:IV.7.4; the expected text is read from the input file);
   - a '/' line is the first source row of a new page (split the text on U+000C) and a '*' line follows its predecessor
     on the same page (§1985:IV.7.2.4);
   - the DATE-COMPILED row reads `DATE-COMPILED. <fixed instant>.`, the heading carries the same instant, and running the
     program, `FUNCTION WHEN-COMPILED` returns that instant (§1985:VI.3.4.4 GR1, §1989:A.2.46.3 RV3);
   - with a nested program, each page's heading names the innermost program of its first line (§1985:VI.3.3.4 GR1,
     §1985:X.3.1.4 GR1);
   - at `--std 85` the CLI writes `<out>.lst` with no option; `--listing off` writes none (in the Unit assembly's
     `ListingCliTests`, which reaches the internal `Program`);
   - a front-end error and a bind error still list the source and the programs; a source that does not exist lists nothing.
2. **The standard hooks, one class per edition, each citing its own edition's rules.** `Listing2023Tests.cs`: LISTING
   OFF/ON with each directive line listed (§2023:7.3.18.3 GR2-GR5); PAGE ejects and is listed, and under OFF neither
   (section 2.3); COPY SUPPRESS lists the COPY statement but not the library text, and a LISTING OFF inside library text
   does not outlive it (§2023:7.2.3.4 GR4, GR5); `>>DISPLAY` with no UPON and with UPON LISTING lands in the listing under
   OFF, in order, and on standard output when no listing is produced (§2023:7.3.12.4 GR1, GR2, GR5a, GR6).
   `Listing2002Tests.cs`: the same LISTING, PAGE and COPY cases against §2002:7.2.15.2 GR2-GR5, §2002:7.2.16.3 GR2, GR3
   and §2002:7.1.2.3 GR4, GR5, the '/' line (§2002:6.2.6.1) and WHEN-COMPILED (§2002:15.80.2 RV3); they are the witnesses
   of section 2.2's 2002 rows. `Listing2014Tests.cs`: the same against §2014:7.3.16.2 GR2-GR5, §2014:7.3.17.3
   GR2, GR3, §2014:7.2.2.3 GR4, GR5 and §2014:15.92.2 RV3. No DISPLAY case at 2002 or 2014: the directive is new in 2023.
   A hook whose rule is the same sentence in the three editions is ONE body, `ListingHookCases` (Conformance,
   parameterized by edition), and each edition's class holds a fact per hook that cites its OWN edition's rule and calls
   that body; `Listing2023Tests`' shared cases call it too, the PAGE-with-no-listing, '/' line and
   WHEN-COMPILED cases at §2023:7.3.19.4 GR3, §2023:6.3.7.2 and §2023:15.99.3 RV3 among them. The GR5 case covers both directions (an
   OFF in library text copied under ON, an ON in library text copied under OFF).
3. **Provenance.** A copybook copied twice with different REPLACING: two blocks, each `R` row's compiled text equal to
   the replacement the test wrote; a diagnostic in the second copy is anchored in the second block. Omitted lines of a
   false `>>IF` are marked and listed.
4. **Sections.** Data map: offsets and lengths computed by hand from the PICTURE clauses of the test's own record, every INDEXED BY index and constant present
   (`ListingDataMapTests`, section 6.6); cross-reference: a fixture with one read, one
   write, one modify (ADD TO) and one definition of the same name yields exactly those four uses at those lines and
   columns, `ADD WS-A` / `TO WS-B` on two lines puts each use on its own line, and `MOVE WS-X (WS-X) TO WS-X` yields two
   reads and one write (section 6.7.1); a line's `Margin` and `Names` equal what the data map and cross-reference say of
   that line, and the text margin and the HTML links render exactly them (`ListingCrossReferenceTests`, Conformance, whose
   program writes the shape as `MOVE T-N (T-N (1)) TO T-N (2)`, since a subscript names an integer item); object-code map: each statement's method and IL
   range equal what the PDB's sequence points say, read independently in the test with `System.Reflection.Metadata` (
   `ListingObjectCodeTests`, Conformance: each statement of the test's own source at its line and column, the PERFORM's second
   range, a copybook copied twice placed per block, the instructions, the statuses without an assembly; `IlDisassemblerTests`,
   Unit: every operand form against ECMA-335 partition III; `ListingSectionRenderingTests`' object-code rows); the
   exception-handling regions (`ExceptionRegionLayoutTests`, Unit, and `ListingExceptionRegionTests`, Conformance, section
   6.9).
5. **Schema.** Every document the tests produce round-trips through the contract (`ListingJson`) with no unknown property.
   `JsonListingWriterTests` (Unit: names, enums,
   left-out nulls, the reader's policy) over a hand-built document holding every member; `ListingJsonTests` (Conformance:
   text and JSON written together, the JSON equal to the document built, each line's text and each file's digest from the
   input files, the DATE-COMPILED replacement at the header's instant, a failed compilation's JSON, a refused JSON file).
   The compile helpers of `Listing1985Tests`, `ListingOutcomeTests` and `ListingJsonTests` hold EVERY document they produce
   to `ListingJsonContract.AssertHolds`: valid against the committed schema and a strict round trip
   (`JsonUnmappedMemberHandling.Disallow`). Validity is checked by `tests/_shared/JsonSchemaSubset.cs`, a validator of the
   keywords the exporter writes (`type`, `properties`, `required`, `items`, `enum`, `format`, the annotations) that treats
   any other keyword as an error, so a schema it does not fully understand cannot pass a document by default; the
   repository takes no JSON Schema package for it.
6. **Output.** `WiseOwl.Cobol.Listing` references no solution project; every section has a method in
   `IListingSectionVisitor<T>` (compile-time); the no-listing path does no work (section 9). Every format is written by the one call as UTF-8 with no byte order mark to a stream left open
   (`ListingOutputTests.EveryFormat_IsWrittenAsUtf8_WithNoByteOrderMark_ToAStreamLeftOpen`), the paginator writes a page before it
   reads a row after it (`PageComposerTests.APage_IsWritten_BeforeTheRowsAfterItAreRead`), and the page holds each instruction once
   (`HtmlListingRendererTests.EachInstruction_StandsOnce_UnderItsLine_AndTheObjectCodeSectionLinksToIt`).  No check is a wall-clock or allocation limit: the API holds the structure (no renderer returns a string).
   The command line's `-` is checked by the two process witnesses section 8 names, and the character entry by
   `ListingOutputTests.EveryFormat_WrittenAsCharacters_IsWhatItsFileHolds`.
7. **Unit tests** of `ListingVisibility` and `PageComposer` over hand-built line lists (one per rule above), and of
   `ListingLineIndex` over hand-built maps (`ListingLineIndexTests`, a copybook copied at two depths, framing
   lines, a file no inclusion holds, omission).
   `TextListingRendererTests.TheFileLineColumn_IsBlankWhereItIsTheListingNumber` reads columns 1-17 of the text rows of a
   source line before an inclusion, the COPY line, a library line and a source line after it (section 6.2, columns 11-16).
7a. **Diagnostics.** The records and their rendered views, the severity map, the placement by frame over hand-built
   maps, the caret, the wrapping and the summary (Unit); a bind error placed, printed and cited, a diagnostic in the second
   copy of a copybook placed in the second block, and one record per printed diagnostic on a front-end error, a bind error and
   a success with warnings (`ListingDiagnosticsTests`, Conformance); the shared citation vectors (`ListingCitationTests` and
   `citation.py --self-test`). Section 6.3 names each.
7b. **Options, program map, statistics and sections.** `ListingSectionsTests`
   (Unit: one spelling, title and text place per section, `standard` and `all`, the parser, a request of no section refused);
   `ListingSectionRenderingTests` (Unit: the line counts, the order and pages of the sections, the program map, the options and
   statistics rows, a section not produced); `ListingCliTests.TheListingSections_ReachTheRequest`;
   `ListingSectionsOfACompilationTests` (Conformance: the program map's nesting and lines, the verbs as written with their
   listing lines through two copies of a library text, the line counts by kind and file, the verbs of a failed bind, the options
   given and defaulted, only the sections asked for in the text and the JSON, no diagnostic printed without its section). The
   tests of one section read that section's pages (`ListingPages`), so a section printed beside it moves nothing they check.
   `JsonSchemaSubset` checks `$ref`, which the exporter writes once the statistics hold one type twice.

7d. **HTML.** `HtmlListingRendererTests` (Unit, over `JsonListingWriterTests.EveryMember`, the document holding every
   member): the page is self-contained and well-formed, every id unique and every link landing on an element of the page; every line a
   row with its text and its file line (empty where it is the listing number, section 6.2), a page break where the model has one; an inclusion an open block, a suppressed one collapsed, a
   line not listed in a collapsed run inside its inclusion's block; a diagnostic under its line, its column marked (a
   supplementary-plane character one position), the summary linking to it and not linking one placed on no line; the compiled text,
   the DISPLAY transfer and the object code under their line; the margin, the data map's facts, the file map, the object-code map and
   the verbs linked; each section in `ListingSections.Order` and one not produced saying why; markup in the source printed as text.
   `ListingHtmlTests` (Conformance): a compiled program's page, every row's text the input files' lines, the library text in its
   inclusion's block, the margin and the data map entry linked both ways, the DISPLAY statement's object code; a program the binder
   refuses writes its page with the error under its line and its column marked. `ListingSectionsTests.EverySection_IsVisitedByTheMethodOfItsName`
   runs the visitor over every section; `ListingOutputTests` and `ListingCliTests` take `html`.
7e. **Flagged constructs.** `FlaggedConstructTests` (Unit), `ListingFlaggedConstructsTests`
   (Conformance); section 6.11 names each.
7e. **Syntax colouring.** `HtmlSyntaxSpanTests` (Unit), `ListingSyntaxSpanTests`
   (Conformance: the fixed-form areas, comment and comment-entry, a continued literal, each word's, literal's and picture
   character-string's category, the 1985 witness, a library text copied twice and a REPLACING-changed word, the page's markup),
   section 7.2.
8. **Failed compilations.** One test per kind of outcome (section 4.6): the sections present and the
   `ListingSectionStatus` of each absent one; the failed-parse test of section 4.4 (the listed pass):
   `tests/WiseOwl.Cobol.Tests.Conformance/Listing/ListingOutcomeTests.cs`, beside the 1985 class's failed-compilation
   case, and `ListingOutcomeMapTests` (Unit) for the backend error no source reaches (section 4.6).

The inventory rows the listing makes testable (`1985-GR-VI.3.4.4-1`, `1985-GR-VI.3.3.4-1`, `1985-GR-X.3.1.4-1`,
the 1985 IV.7 rows, the 2023 LISTING/PAGE/COPY rows and the 2002 and 2014 rows of section 2.2) take these tests as witnesses.

## 11. What the listing does not show

These limits are the design's own:
- A program unit's attributes (COMMON, the externalized name, the .NET type) are in the program map; a class, interface, factory, object or method has none there (section 6.5).
- A reference inside a parameterized definition that depends on the actual parameter is listed as the first expansion resolves it (section 6.7.1).
- A method that is found when the statement runs is no reference (section 6.7.1).

## 12. Documents and records that change with the listing

`docs/conformance/7/DOC-A.1-117.md`; DOC-A.1-200 (the stage; its 2002 and 2014 items); DOC-A.1-53 and DOC-A.1-54 (where DISPLAY UPON
LISTING goes); the inventory rows and derivations section 10 names; `docs/manual/user-guide/command-line.md` and `listing.md`;
`DirectiveStateRegistry`.

## 13. Decisions, each with its reason

1. **Which sections by default?** `standard` (source, diagnostics, options, programs, statistics), the
   rest with `--listing-sections`. IBM's defaults are similar (NOMAP NOXREF NOLIST), `standard` is what a 1985 listing must hold and
   costs +3.5 to +5.4 %, and `all` costs +19.1 to +23.9 % (section 9), most of it the
   object code, IBM's LIST, long and wanted on request.
2. **Should JSON contain every section regardless of `--listing-sections`?** No; one request, one
   document, so the three formats always agree.
3. **Diagnostics carrying their citation as data.** NO second copy; the message is the one source of a
   diagnostic's citations and `ListingCitation.Scan` the one reader of them. `EditionInfo.Cite` chooses among whole TEXTS per edition,
   not a citation value, and the compiler's messages write their citations inline. A structured citation carried beside the text
   would be a second statement of the same fact, kept in step with the first by nothing, and moving every message to it
   would give no reader a benefit the parse does not already give. Every citation in
   a message is checked by `audit_code_citations.py`, so the text the reader parses is a valid citation.
4. **COBOL source-level debugging (`#line` and a portable PDB).** By the owner's ruling every back
   end emits sequence points at COBOL statement granularity and a portable PDB, because the object-code map reads
   them (section 6.9). A .NET debugger steps through COBOL source as a consequence.
5. **Omitted lines shown or hidden.** Shown and marked 'X' (IBM's default NOSKIPSRC); no option hides them.
6. **Publishing the schema at a URL.** The schema is identified by its URN and is at no URL; publishing one is the owner's.
7. **A listing for an expansion's own compilation** (`ExpansionAssemblies`). None; its text is the
   repository's skeleton, and its diagnostics report at the EXPANDS entry of the user's listing.