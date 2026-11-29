## R2 batch 3b (pin 9e65164eb3a9): 1 finding on this note

### `parser-tree-1--modern-csharp--f2#5` (finding, modernize, votes upheld/refuted/upheld/upheld)

**Finding:** CA1062 fires 73 times in a nullable-enabled shard

**Rule:** DESIGN-architecture-review §5.5 (analyzer-first); CA1062 duplicates the compiler nullable-reference-type contract

**Scenario:** 73 CA1062 warnings in this shard (CobolLiteral, NumericLiteral, ClientWrittenTokens and others) ask for ArgumentNullException checks on parameters already declared non-nullable under #nullable enable. Adding the 73 guards would put a runtime check where the compiler already rejects a null at every in-solution caller, and the unactioned warnings bury the rules that carry a real signal.

**Target:** Turn CA1062 off in the Frontend .editorconfig (the NRT annotation is the contract); no guards added.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Frontend/Common/CobolLiteral.cs:78 (IsUnterminated); src/WiseOwl.Cobol.Frontend/Common/CobolLiteral.cs:125 (FormOfToken); src/WiseOwl.Cobol.Frontend/Common/ClientWrittenTokens.cs:26 (OfTexts)

The finding is the same mechanism as this note on another assembly: 73 CA1062 hits in the nullable-enabled parser-tree shard, where this note's disposition is to decide the rule once (off under Nullable=enable) and add no guard wave. It is recorded here and not filed apart. Of the 2 members the findings name, 2 are declared in the files the sites name on the tree after the pin. The sites are the pin's.
