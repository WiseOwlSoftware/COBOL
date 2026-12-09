## R2 batch 3a (pin 9e65164eb3a9): 1 finding on this note

### `preprocessor-2--performance--f1#2` (finding, unify, votes upheld/refuted/upheld/upheld)

**Finding:** Five directive stages each split the whole text into lines and join it back, though most lines are not theirs

**Rule:** DESIGN-architecture-review §5.4 (hot paths: passes over the whole input) and DESIGN-architecture-review §5.1 one mechanism per job (the same Contains / Split / TryParse / Join walk is written five times; PB2156 unified only the three copies of its census family)

**Scenario:** Frontend.cs:408-468 runs TurnDirectiveProcessor, PropagateDirectiveProcessor, RefModZeroLengthDirectiveProcessor, FlagDirectiveProcessor and LeapSecondDirectiveProcessor in sequence over the full text. Each returns early only when the text holds no ">>" at all, so a program with a single >>SOURCE FORMAT line or a >> inside a literal pays, in every one of the five stages, text.Split("
") (an array plus one string per line), a CompilerDirectiveLine.TryParse per line and string.Join of the full text, even when no line was blanked. At the 5,816-line IX113A scale that is 5 x (5,816 line strings plus a copy of the whole text) allocated, 10 whole-text copies in all, for a result that is the unchanged input.

**Target:** One directive-line scan that visits each line once, offers the parsed CompilerDirectiveLine to each owning stage (a table of word to handler, as StageOperandChecks.ByOwner already does for the omitted-branch case) and builds the blanked text once (and returns the original string when no line changed). Alternatively, at minimum, return the input text when no line matched.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Preprocessor/TurnDirectiveProcessor.cs:38-63 (TurnDirectiveProcessor.Process); src/WiseOwl.Cobol.Frontend/Preprocessor/FlagDirectiveProcessor.cs:31-65 (FlagDirectiveProcessor.Process); src/WiseOwl.Cobol.Frontend/Preprocessor/LeapSecondDirectiveProcessor.cs:51-68 (LeapSecondDirectiveProcessor.Process); src/WiseOwl.Cobol.Frontend/Preprocessor/PropagateDirectiveProcessor.cs:46-67 (PropagateDirectiveProcessor.Process); src/WiseOwl.Cobol.Frontend/Preprocessor/RefModZeroLengthDirectiveProcessor.cs:41-62 (RefModZeroLengthDirectiveProcessor.Process)

The finding is the same mechanism as this note, which landed after the pin (commit ba46631146) for the three toggle stages: the five directive stages (the three PB2156 unified, the Turn stage and the Flag stage) each split the whole text into lines and join it back, and the finding's target is one directive-line scan that visits each line once and offers it to the owning stage. After PB2156 the three toggle stages share OnOffDirectiveStage, so the finding is a residual for the Turn and Flag stages. The sibling findings `preprocessor-2--code--f2#3` and `preprocessor-2--duplication--f1#4` were refuted by the adjudication and are not filed. Of the 5 members the findings name, 5 are declared in the files the sites name on the tree after the pin. The sites are the pin's.
