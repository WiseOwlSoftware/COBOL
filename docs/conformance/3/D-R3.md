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
  **WiseOwl COBOL:** (1) by externalized name: the compilation group (GR10 and GR11 a), then b)), then the external repository's entry of that name (A.1 item 66); whichever hits is the unit. (2) When all miss and
  the specifier writes no literal, the unit that DECLARES the word, in the group (a prototype, or a definition, for a program or a
  function one specified before the referencing element) or in the repository, whose recorded word it is. The unit's own
  externalized name is what is activated, and its details are taken by that name (GR10, GR11). Units of one externalized name are
  one unit (§2023:8.3.2.2: "they refer to the same instance"): a prototype and its definition, or a unit of the group and its
  entry of the repository. When units of DIFFERENT externalized names declare the word, no rule says which the specifier names,
  so none is chosen: the specifier is refused with **COBOL1508**, which names each unit and the literal that selects it. Two such
  programs or functions are legal in one group (§2023:8.4.6.3 asks for unique names within one outermost program only, and
  §2023:8.4.6.7 states no uniqueness), two such classes or interfaces are not (§2023:8.4.6.4, COBOL0820), so for those the case arises
  with the repository. Beside a literal the word has no such reading: every rule asks
  its alternatives of "Literal-n, if specified, or" the word "if literal-n is not specified", so `PROGRAM P AS "X"` whose
  literal names nothing is COBOL5962 whatever carries the word P. (3) Whenever step 1 selects a unit and a DIFFERENT unit of
  the kind carries the word — in the compilation group, visible to the element, or in the repository — the externalized name
  is used and the compiler warns **COBOL2969** naming both, unless a literal selected one of the units that carry the word. The
  steps are one search over the group and the repository, so a class of the repository externalized `C` is what `CLASS C` names
  before the group's class `C AS "D"`, with COBOL2969. A parameterized class or interface is searched with the others: a
  specifier names one definition, parameterized or not, for an EXPANDS phrase that refers to it and for every other reference,
  so an EXPANDS phrase whose specifier names a definition without a USING clause is refused (COBOL2240, GR5 and GR8), and a
  reference outside the REPOSITORY paragraph to a word that names a parameterized one is (GR1 and GR7). The standard class BASE and
  the interfaces of §2023:16.2 answer the names the standard gives them after steps 1 and 2: a class of the program that is externalized
  BASE, or whose word is BASE, is the one `CLASS BASE` names, in the group or in the repository, so a unit means one class whether it is
  compiled with that class or apart from it. A specifier of the definition it is written in, or of a containing one, is
  ignored (SR5, SR8, SR11, SR15) and is not asked. A specifier legal only by the word of one unit takes
  step 2, and one that nothing answers is REPO-1 (COBOL5962). A class declared `AS ""` is externalized as the
  zero-length name (§2023:11.3.3 SR1 omits the exclusion every other clause states) and is compared by it as any other; a specifier cannot
  write that literal (SR2), so step 2 is its one way, and COBOL1508 and COBOL2969 say so. A property has one name only (its accessors have no AS phrase),
  so SR16 has step 1 alone (D-R5). A specifier therefore reads the repository's word index for step 3 even when the group
  answers step 1. Witnesses:
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/dr3_program_named_by_its_word`,
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/dr3_program_word_in_repository`,
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/dr3_program_externalized_name_first`,
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/dr3_class_word_in_repository`,
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/dr3_class_of_zero_length_name_in_repository`,
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/dr3_units_of_one_word_by_literal`,
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/dr3-program-word-of-two-programs`,
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/dr3_plain_and_parameterized_of_one_word`,
  `conformance:wiseowl/cases/12.3.8-REPOSITORY/dr3_class_externalized_name_in_repository_first`,
  `conformance-test:RepositoryWordOfSeveralUnitsTests.AWordTwoUnitsOfTheGroupHave_IsRefused`,
  `conformance-test:RepositoryWordOfSeveralUnitsTests.AWordAUnitOfTheRepositoryHasToo_IsRefused`,
  `conformance-test:RepositoryWordOfSeveralUnitsTests.AWordTwoClassesHave_IsRefused`,
  `conformance-test:RepositoryWordOfSeveralUnitsTests.AClassOfTheZeroLengthName_IsNamedByItsWord`,
  `conformance-test:RepositoryWordOfSeveralUnitsTests.AStandardName_IsTheProgramsDefinitionFirst`,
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
