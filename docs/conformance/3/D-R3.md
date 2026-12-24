- **D-R3 — which unit a REPOSITORY specifier `{PROGRAM | FUNCTION | CLASS | INTERFACE} U` names, by its externalized name
  and by its word** (owner decision for a function, applied as the one rule of every specifier;
  `docs/rearchitecture/DESIGN-external-repository.md` §8.3). §2023:12.3.8.4 GR10 and GR11 take the details of a program and
  of a function by EXTERNALIZED name: a) "if the externalized name of the function prototype is the externalized name of a
  function definition specified previously in the same compilation group" (11) a)), b) a prototype definition of that
  externalized name, c) the external repository; their NOTEs make the externalized name the literal, or the word itself
  without AS. §2023:12.3.8.3 SR14 and SR10 state LEGALITY with alternatives one of which is the WORD — "the name of a program
  prototype specified in this compilation group", "the name of a program definition specified previously in this compilation
  group" (14)), and SR10 the same of a function — and §2023:8.4.6.7 lets a user-function-name be referenced "in the REPOSITORY paragraph of any
  source element that follows that function definition". SR6 and SR9 ask for information for the class or interface of the
  literal or the word, and GR6 and GR9 leave to the implementor how it is determined which one is used. With
  `PROGRAM-ID. PX AS "P"` and `PROGRAM-ID. P AS "Q"` both ahead of `PROGRAM P`, the word and the externalized name are two
  programs and the standard does not rank them; GnuCOBOL 3.2.0 resolves a function by externalized name only (measured).
  §2002:12.2.7.2 and §2002:12.2.7.3, and §2014:12.3.7.2 and §2014:12.3.7.3, state the same rules under the same numbers.
  **WiseOwl COBOL:** (1) by externalized name: the compilation group (GR10 and GR11 a), then b)), the standard class BASE for a
  class, then the external repository's entry of that name (A.1 item 66); whichever hits is the unit. (2) When all miss and
  the specifier writes no literal, the unit that DECLARES the word: in the group, the definition (for a program or a function,
  one specified before the referencing element), else the prototype of that name; else the repository entry whose recorded word
  it is. The unit's own externalized name is what is activated. Beside a literal the word has no such reading: every rule asks
  its alternatives of "Literal-n, if specified, or" the word "if literal-n is not specified", so `PROGRAM P AS "X"` whose
  literal names nothing is COBOL5962 whatever carries the word P. (3) Whenever step 1 selects a unit and a DIFFERENT unit of
  the kind carries the word — in the compilation group, visible to the element, or in the repository — the externalized name
  is used and the compiler warns **COBOL2969** naming both. A parameterized class or interface, named by the specifier an
  EXPANDS phrase refers to, follows the same steps. A specifier of the definition it is written in, or of a containing one, is
  ignored (SR5, SR8, SR11, SR15) and is not asked. Legal source is never rejected: a specifier legal only by the word takes
  step 2, and one that nothing answers is REPO-1 (COBOL5962). A property has one name only (its accessors have no AS phrase),
  so SR16 has step 1 alone (D-R5). A specifier therefore reads the repository's word index for step 3 even when the group
  answers step 1. Witnesses:
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/dr3_program_named_by_its_word`,
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/dr3_program_word_in_repository`,
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/dr3_program_externalized_name_first`,
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/dr3_class_word_in_repository`,
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/doc163_class_and_interface_named_by_word`,
  `conformance:cases/11.5-FUNCTION-ID/pb989_function_externalized_name_wins`,
  `conformance:cases/11.5-FUNCTION-ID/pb989_function_prototype_externalized_name`,
  `conformance:cases/8.3.2.2-User-defined-words/pb303_as_externalized_name`,
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/dr3_function_named_by_its_word`,
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/pb2103_function_word_in_repository`,
  `conformance:cases/12.3.8-REPOSITORY/pb7833-function-literal-names-nothing`,
  `conformance:cases/12.3.8-REPOSITORY/pb8551-program-literal-names-nothing`,
  `conformance-test:RepositoryDetailsOrderTests.ExternalizedNameWins_AndTheFunctionThatOnlyTheWordNamesIsReported`,
  `conformance-test:RepositoryDetailsOrderTests.ExternalizedNameWins_ForEveryKindOfSpecifier`,
  `conformance-test:RepositoryDetailsOrderTests.AnAsLiteralThatNamesTheOtherFunction_SelectsItWithoutAWarning`,
  `conformance-test:RepositoryDetailsOrderTests.APrototypeAndItsDefinition_AreOneFunction_AndDrawNoWarning`.
