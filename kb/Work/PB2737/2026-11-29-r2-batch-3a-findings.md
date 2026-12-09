## R2 batch 3a (pin 9e65164eb3a9): 1 finding on this note

### `preprocessor-1--duplication--f2#2` (finding, unify, votes upheld/upheld/upheld)

**Finding:** A frontend-inline FLAG warning and its ON/OFF fold are built a second time beside the bound-option path, and the two already differ

**Rule:** DESIGN-architecture-review §5.2: two mechanisms for one job; DirectiveStateRegistry itself names FLAG-02/14 as held by two stages

**Scenario:** FlagConformancePass.Flag (FlagConformancePass.cs:310-318) reports an EditionDiagnostic carrying FlagDirectiveLine.ConstructId(info) (the suppress key) and info.Citation, with the option word omitted when it equals the directive word. DirectiveDiag.FlagWarn (ConditionalCompilationProcessor.cs:1213-1219) rebuilds the same message by hand, always appends the option word, and calls bag.ReportWarning with no ConstructId and no Citation. Its doc says the two sites are indistinguishable to the user; they are not: a flag-14-evaluate or flag-14-compile-time-arithmetic-expressions suppress key carries no ConstructId on the CC path. FlagScanState (1.. 724-743) likewise re-implements, incrementally, the last-toggle-before-the-site fold that the binder FlagState and DirectiveTimeline.TryLastInEffectBefore already own.

**Target:** one FlagWarning builder in FlagDirectiveLine (or FlagOptionInfo) that yields code, ConstructId, message and citation, called by both sites; FlagScanState replaced by the DirectiveTimeline fold over FlagEvents read at the directive line

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Preprocessor/ConditionalCompilationProcessor.cs:1213-1219 (DirectiveDiag.FlagWarn); src/WiseOwl.Cobol.Frontend/Preprocessor/ConditionalCompilationProcessor.cs:719-743 (FlagScanState); src/WiseOwl.Cobol.Compiler/Validation/FlagConformancePass.cs:310-318 (FlagConformancePass.Flag)

The finding is the same mechanism as this note: a FLAG warning and its ON/OFF fold built in the frontend stage and again on the bound-option path, and the two already differ. It adds the target of one FlagWarning builder called by both sites. It is recorded here and not filed apart. Of the 3 members the findings name, 3 are declared in the files the sites name on the tree after the pin. The sites are the pin's.
