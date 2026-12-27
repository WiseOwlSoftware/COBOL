---
order: 3
---
3. **VALIDATE facility** (§2023:14.9.50, §2023:13.16–13.18, F.2 item 5 / **Annex A.4.14**, claimed in §5): implemented, and documented here. Where the statement reaches no storage, occurrence count or default for an operand
   part it refuses by name, **COBOL7363**, an Error because validating part of an operand would call a record valid that the standard calls
   invalid; no known program draws it:
   * the `VALIDATE` **statement** (§2023:14.9.50; ISO/IEC 1989:2002 §14.8.46): **implemented**: the statement, its operands (one implicit VALIDATE per identifier-1,
     §2023:14.9.50.4 GR3), the elements of the operand with a table's occurrences looped (GR2, GR7 b), stage one's PICTURE/USAGE
     format check of numeric, alphabetic, boolean and edited items (GR6 a; an edited item's content is one its PICTURE admits,
     §2023:13.18.40.4 GR15, a format-2 picture under the locale current at the check, GR19), the DEFAULT value (GR6 a, §2023:13.18.17), stage two's input
     distribution to each DESTINATION receiver (GR6 b, §2023:13.18.18) over the occurrence count stage one reads where it meets the table and holds for every later stage (GR7 c), a record of a
     RECORD VARYING ... DEPENDING file processed as though filled with spaces beyond the DEPENDING item's length (GR8), the overlap
     rules (GR9, GR10, **COBOL9098**, the implementor's choice D-VALIDATE-OVERLAP of §3), stage three's content validation (GR6 c), stage four's relation validation (GR6 d) and stage
     five's **EC-VALIDATE-FORMAT**, **EC-VALIDATE-CONTENT** and **EC-VALIDATE-RELATION** (GR6e), each nonfatal, and its VALIDATE-STATUS
     update after them. A DEFAULT clause naming an element of the operand that it follows (GR10's exception) reads that element as a
     condition does, its own default where stage one establishes it and its content otherwise (§2023:13.18.17.4 GR1, GR2) <!-- maintainers: `conformance:cases/13.18.17-DEFAULT/pb7235-default-names-earlier-element` -->. Its OPERANDS are screened against §2023:14.9.50.3: every identifier-1 is resolved (an undefined name
     is the ordinary **COBOL1639**) and screened against SR1 (reference-modified, or not described in the file, linkage, local-storage or
     working-storage section, **COBOL4777**), SR2 (class index, message-tag, object or pointer, **COBOL4778**), SR4 (a 66-level entry) and
     SR5 (ANY LENGTH), **COBOL4779**. SR3 (an entry within identifier-1 whose VALIDATE-STATUS clause names identifier-1 or an item within it) is **COBOL4779**, and SR6 is
     **COBOL1607**. An operand part whose storage the element walk cannot reach is refused by name, **COBOL7363**, never validated in part;
     no known program reaches such a part.
     <!-- maintainers: Pinned by `conformance:cases/14.9.50-VALIDATE/*` and the control
     `conformance:wiseowl/cases/14.9.50-VALIDATE/pb3568-validate-legal-operands-inert`. -->
   * the **`DEFAULT` and `DESTINATION` clauses** (§2023:13.18.17, §2023:13.18.18; built with the statement's stage two):
     their syntax rules are asked once per entry, DEFAULT SR1 and DESTINATION SR3 as **COBOL9097**, the MOVE validity each defines (DEFAULT
     SR2, DESTINATION SR1) through the MOVE statement's own screen; each is written at most once in an entry (**COBOL2423**). Their operands
     name what the entry's own source element sees (a method's items for a method's entry); a contained program's VALIDATE of its
     container's GLOBAL record distributes by the container's clauses through the operands the container bound in its own scope (a local
     item of the container, or a name the contained program re-declares, is the container's item), a function an operand activates
     included, which runs in the contained program's statement<!-- maintainers: `conformance:cases/13.18.18-DESTINATION/pb5577-destination-contained-function`, `conformance:cases/14.9.50-VALIDATE/pb7235-validate-contained-activations` -->. A variable-length group has a default value and a
     DESTINATION as any group does, its all-spaces test (§2023:13.18.17.4 GR1 b) made over its current content<!-- maintainers: `conformance:cases/13.18.17-DEFAULT/pb7235-default-variable-length-group` -->. GR9 and GR10 refuse only an overlap certain at compile time (another occurrence of the operand's
     table is legal). <!-- maintainers: Pinned by
     `conformance:cases/13.18.18-DESTINATION/pb5577-validate-default-destination` and its refusals. -->
   * the **`CLASS` clause** (§2023:13.18.11) and the `VALUE` clause's **format-5 content-validation entry** (§2023:13.18.63;
     §2023:13.16.2 format 4), built with the statement's stage three: CLASS SR1 (a subject not of class alphabetic, alphanumeric or
     national) and format-5 SR37 (VALID and INVALID for one conditional variable) are **COBOL9446**, as is a WHEN SET TO FALSE phrase on a
     format-5 entry, which the format does not print; its connectives follow SR39 (**COBOL2177**). The CLASS operand is a class condition
     bound by the class condition's own rules (§2023:8.8.4.4.3), and a named format-5 entry is also an ordinary condition-name
     (§2023:13.16.4 GR4). A WHEN condition reads the default value stage one establishes for an element of the operand
     (§2023:13.18.17.4 GR1), as the INVALID clause does below. A container's entry with a WHEN phrase validated in a contained program
     is checked by the condition the container bound in its own scope, the functions it activates included (see the INVALID clause
     below). A group's CLASS clause checks a numeric, numeric-edited or boolean subordinate of usage
     display or national on its characters (§2023:13.18.11.4 GR3, GR4) <!-- maintainers: `conformance:cases/13.18.11-CLASS/pb7235-group-class-numeric-subordinate` -->. Over a subordinate whose usage is neither, only NUMERIC over
     a numeric item applies, as the class condition over the item; every other test leaves it unchecked (section 3,
     D-VALIDATE-CLASS-NON-CHARACTER) <!-- maintainers: `conformance:cases/13.18.11-CLASS/pb7235-group-class-non-character-subordinate` -->. <!-- maintainers: Pinned by
     `conformance:cases/14.9.50-VALIDATE/pb5577-validate-content-stage` and its refusals. --> At `--std 2023` no
     content-validation entry stands below a group that has one (§2023:13.18.63.3 SR36 applies SR13 to format 5; **COBOL1702**) <!-- maintainers: `conformance:cases/13.18.63-VALUE/content-entry-group-and-subordinate` -->; the rule weighs entries of format 5 with one another only, and
     COBOL-2002 and COBOL-2014 state it for formats 1 and 2 (§2002:13.16.61.2 SR11, §2014:13.18.63.2 SR12), so a condition-name or an initial
     value there, and such an entry at those editions, stay legal. Stage three checks a subordinate before its group
     (§2002:14.8.46.3 GR6c) and activates a function in a WHEN condition at the check, after stage two's moves (§2023:8.4.3.2.4 GR1) <!-- maintainers: `conformance:cases/14.8.46@2002-VALIDATE-statement/pb5577-validate-content-order` and, at 2023 `conformance:cases/14.9.50-VALIDATE/validate-content-of-an-item-before-its-group` -->. Each entry's WHEN condition activates its functions once per
     check, in entry order, however many entries the check asks (§2002:13.16.61.3 GR22) <!-- maintainers: `conformance:cases/14.9.50-VALIDATE/pb5577-validate-content-when-once` -->.
   * the **`INVALID` clause** (§2023:13.18.31), built with the statement's stage four: every one an entry writes is kept and the
     conditions act as one joined by OR (§2023:14.9.50.4 GR6d); SR1 (a subject of class index, message-tag, object or pointer) is
     **COBOL9097**; the clause takes effect only while the element's indicator is still valid (§2023:13.18.31.4 GR2), and a subordinate is
     checked before its group. After the VALUE clause of an entry that is not level 88, `INVALID WHEN` is this clause, its one conforming
     reading (format 5 of the VALUE clause is level 88's alone, §2023:13.18.63.3 SR33, which still names `IS INVALID` there, **COBOL2167**).
     A reference the condition makes to an element of the operand reads the default value stage one established for it, where one is and
     it can differ from the content (§2023:13.18.17.4 GR1: "any subsequent reference to that data item during the execution of the current
     VALIDATE statement uses the default value rather than the actual content of the item"), the content otherwise, in a subscript or a reference modifier's position too
     <!-- maintainers: `conformance:cases/13.18.17-DEFAULT/pb7235-default-read-in-position` --> and in the argument of a user-defined function the condition
     activates <!-- maintainers: `conformance:cases/13.18.17-DEFAULT/pb7235-default-read-in-function-argument` -->. A contained program validating its
     container's GLOBAL record evaluates the container's PRESENT WHEN, INVALID and content-validation WHEN conditions as the container
     bound them, in its own scope (§2023:8.4.6.2.1 GR3a: a local item or condition-name of the container, or a name the contained program
     re-declares, is the container's), with the VARYING counters and default values its own statement establishes, a function the condition activates running at each
     evaluation in the contained program's statement (§2023:8.4.3.2.4 GR1) <!-- maintainers: `conformance:cases/13.18.31-INVALID/pb7235-invalid-contained-function` -->. A table(ALL)
     function argument is "as if each table element associated with that subscript position were specified" (§2023:15.3 AR14), so each
     element it enumerates reads its default where one is established, a reference-modified argument each element's modification of the
     value read <!-- maintainers: `conformance:cases/13.18.17-DEFAULT/pb7235-default-read-in-table-all` -->. When identifier-1 is a table element, a reference to an occurrence outside it reads the content, since no default is
     established for an item outside the operand: decided at compile time for literal subscripts
     <!-- maintainers: `conformance:cases/13.18.17-DEFAULT/pb5577-validate-condition-reads-other-occurrence` --> and at run time otherwise, in every storage
     form a table takes <!-- maintainers: `conformance:cases/13.18.17-DEFAULT/pb7235-validate-condition-reads-run-time-occurrence`, `pb7235-validate-run-time-occurrence-storage-forms` -->. An element whose content check's WHEN phrase activates a function is checked on relation from stage three's answer for each
     occurrence (§2023:14.9.50.4 GR5: indicators "are assigned independently to each occurrence"), so the function runs once per check <!-- maintainers: `conformance:cases/14.9.50-VALIDATE/pb5577-validate-relation-after-content-function` -->. <!-- maintainers: Pinned by
     `conformance:cases/14.9.50-VALIDATE/pb5577-validate-relation-stage` and its refusals. -->
   * the **`PRESENT WHEN` clause, format 2** (§2023:13.18.41), built with the statement's walk: condition-2 is evaluated once per
     occurrence at the format validation stage (§2023:13.18.41.4 GR5) and, where false, the subject and every item subordinate to it are
     processed at no stage (GR5 b), so a REDEFINES view written with it is selected per record (§2002:13.16.42.3 GR3). Condition-2 reads
     the default value stage one establishes for an element of the operand (§2023:13.18.17.4 GR1), as Annex D.22.8.2's `IN-TYPE` does. SR1
     (a strongly-typed group item or an item subordinate to one, a type declaration's own entries included) is **COBOL9097**, and so is
     the clause in a level-1 or level-77 entry (§2023:13.16.3 SR20; §2002:13.14.2 SR18). GR6 (no
     reference to a later DESTINATION operand) is a rule on the program the implementation needs no check for: condition-2 is evaluated
     before stage two moves anything. <!-- maintainers: Pinned by `conformance:cases/13.18.41-PRESENT-WHEN/pb5577-validate-present-when` and its refusals. -->
   * the **`VARYING` clause's validation leg** (§2023:13.18.64), built with the statement's walk: each counter is a temporary integer
     (GR1, an `Int128`) established at every stage for each occurrence of its table the statement processes, FROM for the first and BY
     added for each later one, in the order the clause writes them (GR3), and readable as a subscript of a DESTINATION receiver, in the
     DEFAULT identifier, and in the WHEN, INVALID WHEN and PRESENT WHEN conditions of its entry and the entries below (GR4, SR2). A DEFAULT
     identifier that reads a counter is established again at each occurrence and held per occurrence, so a stage-two move into the storage
     it reads changes no default <!-- maintainers: `conformance:cases/13.18.17-DEFAULT/pb7235-default-held-per-occurrence` -->, an element of a
     dynamic-capacity table's included <!-- maintainers: `conformance:cases/13.18.17-DEFAULT/pb7235-default-dynamic-capacity-occurrence` -->; one occurrence of
     a table in a BASED, EXTERNAL or REDEFINES record is addressed by the occurrence numbers its reference gives<!-- maintainers: `conformance:cases/14.9.50-VALIDATE/pb7235-validate-view-occurrence` -->. A noninteger FROM or BY value sets the fatal
     **EC-VALIDATE-VARYING** when its checking is enabled and the statement ends unsuccessful (GR6; a RESUME NEXT STATEMENT continues
     after it). SR1 (no OCCURS clause), SR2 (data-name-1 defined elsewhere) and SR3 (data-name-1 in its own FROM) are **COBOL9097**.
     ⚖ Implementor choice where the standard is silent: when identifier-1 is one occurrence of a table whose entry writes the clause
     (§2023:14.9.50.4 GR7 a), its counters hold the values GR3 gives that occurrence, set for occurrence 1 and advanced through the one
     identifier-1's subscript names, at each stage; GR7 b and GR3 speak only of the repetitions the statement processes, and this is the
     value the same occurrence holds when the whole table is validated. A contained program validating its container's GLOBAL record
     evaluates the expressions as the container bound them (a local item of the container is the container's), a function one
     activates included. <!-- maintainers: Pinned by
     `conformance:cases/13.18.64-VARYING/pb5577-validate-varying`, `pb5577-validate-varying-default-noninteger`,
     `pb5577-validate-varying-pinned`, `pb5577-validate-varying-contained` and its refusals. -->
   * the **`VALIDATE-STATUS` / `VAL-STATUS` clause** (§2023:13.18.62), built with the statement's stage five: each clause is screened once per
     entry against SR1 (the MOVE statement's own screen), SR2 (a zero-length literal-1, from 2014), SR3 (an OCCURS clause with the DEPENDING
     phrase), SR5 to SR8 and a stage the ON phrase names twice (§2023:5.2.6.4), each **COBOL9097**; SR4 (an identifier-2 no VALIDATE statement
     of the compilation group reaches) is asked once the procedure divisions are bound, also **COBOL9097**, and a DESTINATION receiver that
     contains one is **COBOL9097** (§2023:13.18.18.3 SR2). At stage five, after the exception conditions, each entry whose identifier-2 is an
     element of the operand tries its clauses in the order written (GR5): ERROR takes effect when identifier-2's indicator is invalid on a
     stage the ON phrase names (any stage without it), NO ERROR when it is valid on every one (GR2, GR3), several identifier-2s joined by
     OR, and the one that takes effect moves literal-1 or identifier-1 to the subject (GR4); when none does, the subject is initialized
     (GR6), and an identifier-2 not processed is neither valid nor invalid (GR7). An entry subject to OCCURS clauses takes one status per
     occurrence (GR8). <!-- maintainers: Pinned by `conformance:cases/13.18.62-VALIDATE-STATUS/pb5577-validate-status-stages`, the Annex E.19.7.1 example
     `pb5577-validate-status-annex-example` and its refusals. -->
   * the **EC-VALIDATE** family (§2023:14.6.13.1.6 Table 13): **EC-VALIDATE-FORMAT**, **EC-VALIDATE-CONTENT** and **EC-VALIDATE-RELATION**
     are raised by the statement's stage five and **EC-VALIDATE-VARYING** where a VARYING counter is set; each resolves as an ordinary
     exception-name.
   An optional element, obsolete in 2023 (§2023:4.2.13; §2014:F.2 does not list it). ⚠ `PRESENT WHEN` and `VARYING` are **shared** with report writer,
   which IS claimed (Annex A.4.11 items 14 and 20; §5 records it *Claimed*) — the two legs
   are told apart by WHERE the clause is written, and the report-group forms are untouched.
   ⚖ The **`CLASS` clause (§2023:13.18.11)** belongs to this facility. Annex A.4 never lists it under any optional module and it is the only clause of the group
   carrying no "obsolete feature" NOTE, so the standard leaves the disposition open; the deciding ground is §2023:13.16.2 itself,
   whose printed Format-1 *validation-clauses* block opens with `[ class-clause ]` and maps it to
   "13.18.11, CLASS clause", while §2023:13.18.11.1 leaves the clause no content outside the module. A.4.1's second
   sentence carries the licence to an optional element's associated rules "even if not explicitly listed".
   ⚠ **`CLASS` is reserved at every edition** (§2023:12.3.7's SPECIAL-NAMES `CLASS` clause, continuous since 1985),
   unlike its siblings; at `--std 85` the data-description `CLASS` clause is refused by its edition (COBOL0900, a COBOL-2002
   introduction), and §2023:12.3.7's own `CLASS` clause together with the §2023:8.8.4.4 class condition stay **claimed and
   implemented**.
   ⚠ §2023:13.18.40.4 GR15/GR19 (PICTURE "takes effect during the format validation stage") have no syntax of their
   own; they are general rules about what a supported clause does *inside* a VALIDATE statement, and the statement's stage-one
   format check is their implementation for the items it covers.
