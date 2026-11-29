## R2 batch 3b (pin 9e65164eb3a9): 2 findings on this note

### `data-binding-1--architecture--f1#4` (finding, unify, votes upheld/upheld/upheld)

**Finding:** AlphabetDef and NationalAlphabetDef are one record written twice, and every consumer carries them as a parallel pair

**Rule:** one rule in one place; parallel mechanisms are the anti-pattern (DESIGN-architecture-review §5.2)

**Scenario:** AlphabetDef and NationalAlphabetDef share Table, Locale, Phrase, CodeName and repeat IsIdentity, HighValue, LowValue and CodedSet member for member, differing by National:false/true and the extra HasCollatingSequence flag; CodedCharacterSet already carries a National flag. The pair is then carried as two parallel optional fields in CollatingAlphabet and SortCollation, and ChoiceIndicators.ForPhrasePair builds the same alphanumeric/national pair at the clause level. A rule change to HighValue or CodedSet (a new default, a locale arm) is made in one record and missed in the other, and PB2399 moves both records to compiler.model unchanged, which fixes their layer but not the duplication (31 uses of NationalAlphabetDef in 14 files, 38 of AlphabetDef).

**Target:** one AlphabetDefinition with a class (alphanumeric or national) and the collating-sequence fact on it, with the pair types holding one definition per class selected by that class; moved to compiler.model by PB2399 as one type

**Finding sites (the pin's):** src/WiseOwl.Cobol.Compiler/Binding/CollatingModel.cs:172-176 (CollatingAlphabet); src/WiseOwl.Cobol.Compiler/Binding/CollatingModel.cs:197-215 (AlphabetDef); src/WiseOwl.Cobol.Compiler/Binding/CollatingModel.cs:256-275 (NationalAlphabetDef); src/WiseOwl.Cobol.Compiler/Binding/CollatingModel.cs:616-619 (SortCollation)

### `data-binding-1--duplication--f2#2` (finding, unify, votes upheld/upheld/upheld)

**Finding:** AlphabetDef and NationalAlphabetDef are one concept in two near-identical records, and every consumer branches twice

**Rule:** Two mechanisms for one job (DESIGN-architecture-review §5.2): the alphanumeric and national collating alphabet differ by a flag, not by behaviour

**Scenario:** CollatingModel.cs AlphabetDef (197-217) and NationalAlphabetDef (256-275) repeat Table/Locale/Phrase/CodeName, IsIdentity, HighValue, LowValue and CodedSet (the latter differing only in National: false/true). CollatingAlphabet and SortCollation then carry a nullable pair, and consumers repeat the same two-armed handling: SpecialNamesBinder.cs:327 and :335 (def.IsIdentity ? null : def, once per type), SortBinder.cs:809 and :827, SpecialNamesBinder.Alphabets.cs:198 (a is not null ? a.CodedSet : n!.CodedSet), FileControlBinder.cs:634-636, ConditionBinder.cs:1214. A fix to the identity or HIGH-VALUE rule in one record is missed in the other, and the national-only HasCollatingSequence flag leaks into the pair handling.

**Target:** One AlphabetDef carrying a CodedSetClass (Alphanumeric/National) and HasCollatingSequence, with CollatingAlphabet and SortCollation holding it per class; the duplicated consumer branches collapse onto it.

**Finding sites (the pin's):** src/WiseOwl.Cobol.Compiler/Binding/CollatingModel.cs:197-217 (AlphabetDef); src/WiseOwl.Cobol.Compiler/Binding/CollatingModel.cs:256-275 (NationalAlphabetDef); src/WiseOwl.Cobol.Compiler/Binding/SpecialNamesBinder.cs:327-335; src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/SortBinder.cs:809-827

Both findings are the one mechanism and are about this note's own target: PB2399 moves AlphabetDef and NationalAlphabetDef to compiler.model as two types, and each finding says they are one record written twice (a CodedSetClass of alphanumeric or national and the collating-sequence fact on one AlphabetDefinition), with every consumer (CollatingAlphabet, SortCollation, SpecialNamesBinder, SortBinder) branching twice. The second was upheld with no note named by the collector because its upheld bucket does not match against the register. The move should land the unified type, not the pair. They are recorded here and not filed apart. Of the 8 members the findings name, 8 are declared in the files the sites name on the tree after the pin. The sites are the pin's.
