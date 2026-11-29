## R2 batch 3a (pin 9e65164eb3a9): 1 finding on this note

### `preprocessor-1--modern-csharp--f1#7` (finding, modernize, votes upheld/refuted/upheld/upheld)

**Finding:** CA1062: sixteen public-method parameters flagged in a nullable-enabled assembly

**Rule:** DESIGN-architecture-review §5.5 (analyzer-first modern C#) and DESIGN-architecture-review §3 R2 (a finding is one analyzer rule applied across the shard)

**Scenario:** CA1062 reports 16 sites. Each parameter is declared non-nullable under NRT (IToken token, IList<IToken> tokens, DiagnosticBag diagnostics), so the compiler already warns every in-solution caller that passes null; the analyzer adds a second, runtime guard the repository's no-wrapper doctrine would not write by hand. 16 ArgumentNullException.ThrowIfNull lines would add code to hot scan paths such as LastLineOf (called per token) for callers that cannot pass null.

**Target:** Turn CA1062 off in the analyzer globalconfig for the nullable-enabled projects (NRT is the contract), or narrow the public surface so the rule has nothing to report. Do not add 16 guards.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Preprocessor/AreaPlacement.cs:88 (FixedFormAreas.LastLineOf); src/WiseOwl.Cobol.Frontend/Preprocessor/AreaPlacement.cs:103 (FixedFormAreas.LineOpeningsInAreaA); src/WiseOwl.Cobol.Frontend/Preprocessor/CobolWordsDirectiveProcessor.cs:53 and :116 (Process); src/WiseOwl.Cobol.Frontend/Preprocessor/CompilationVariableEvent.cs:47 and :58 (CompilationVariableTimeline); src/WiseOwl.Cobol.Frontend/Preprocessor/ConditionalCompilationProcessor.cs:101 (Manipulate); src/WiseOwl.Cobol.Frontend/Preprocessor/ConditionalCompilationResult.cs:51 (KeyImplicitOps); src/WiseOwl.Cobol.Frontend/Preprocessor/DirectiveResults.cs:49 (WithStackOps); src/WiseOwl.Cobol.Frontend/Preprocessor/DirectiveSiteProcessor.cs:80, :87, :104; src/WiseOwl.Cobol.Frontend/Preprocessor/DirectiveStateStack.cs:264 and :294 (DirectiveTimeline<T>); src/WiseOwl.Cobol.Frontend/Preprocessor/FlagDirective.cs:194 and :343

The finding is the same mechanism as this note on another assembly: sixteen CA1062 hits on public-method parameters of the nullable-enabled preprocessor, where this note's disposition is to decide the rule once (off under Nullable=enable) and add no ThrowIfNull guard wave. It is recorded here and not filed apart. The batch's other CA1062 finding (`preprocessor-2--modern-csharp--f1#3`) is a lead and is not filed. Of the 5 members the findings name, 5 are declared in the files the sites name on the tree after the pin. The sites are the pin's.
