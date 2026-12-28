
- **D-CLAUSE-SUBSCRIPT — a data-name-n clause operand may be subscripted wherever its clause's own rule refuses no subscript, at
  COBOL-2002, COBOL-2014 and COBOL-2023; a subscript on an operand a statement references is evaluated at that statement, a
  record key's is an integer literal (§2002:5.1.3, §2023:5.2.4)**: §2002:5.1.3 lists, as an operand, "a) User-defined word, including qualification and subscription if
  needed", §2023:5.2.4 reads "User-defined word, including qualification and subscripting if needed", and §2014:E.2 item 25 states
  the default outright: "wherever data-name-n appears in a general format, it may be subscripted, qualified, or both", restricted
  only where "Syntax rules have been added to specific syntactic structures". A table element reference shall be subscripted
  (§2002:8.4.1.2.2 SR5, §2023:8.4.2.3.3 SR5), so where a clause's rule refuses no subscript, `RELATIVE KEY IS RK(2)` (2002) or
  `ASSIGN USING F-NAME(2)` (2002, 2014, 2023) is the way a table element is named, and §2023:8.4.2.3.3 SR2/SR3/SR5 and
  §2023:8.4.2.3.4 GR2 (their 2002 and 2014 counterparts §2002:8.4.1.2.2, §2014:8.4.1.2.2 and §2002:8.4.1.2.3, §2014:8.4.1.2.3) judge the subscripts (COBOL2096, COBOL2097,
  COBOL2270, COBOL7355).
  **Edition scope, clause by clause**:
  - COBOL-2002: FILE STATUS (§2002:12.3.4.7.2 SR1), RECORD KEY (§2002:12.3.4.12.2 SR1), ALTERNATE RECORD KEY (§2002:12.3.4.5.2
    SR1), RELATIVE KEY (§2002:12.3.4.13.2 SR1), key-level COLLATING SEQUENCE (§2002:12.3.4.6.2 SR4), CONTROL and its TYPE CH/CF and
    RESET ON twins (§2002:13.16.15.2 SR3), the READ and START KEY phrase (§2002:14.8.29.2 SR11), ASSIGN USING (§2002:12.3.4.2 SR8)
    and RECORD VARYING DEPENDING ON (§2002:13.16.41.2 SR5) admit the subscript, each saying only that the operand "may be qualified"
    or printing no rule about it; so do LINAGE (§2002:13.16.32.2 SR1), OCCURS DEPENDING ON in the data and the report section
    (§2002:13.16.36.2 SR2), PADDING CHARACTER (§2002:12.3.4.10.2 SR2) and SAME AS (§2002:13.16.47.2 SR1). SAME AS
    data-name-1 is then an item subordinate to an OCCURS entry, never one carrying its own (§2002:13.16.47.2 SR5), and every
    occurrence has the one description it copies.
  - The table SORT's key data-name at COBOL-2002 prints no rule about a subscript (§2002:14.8.36.2 SR14), but it names the key data
    item of every table element: "the table element containing the key data item with the lower value has the lower occurrence
    number" (§2002:14.8.36.3 GR18), and a subscript would name the key data item of one element. **Wise Owl COBOL refuses it at
    COBOL-2002** (COBOL2024), as COBOL-2014 and COBOL-2023 do in words (§2014:14.9.36.2 SR14b, §2023:14.9.40.3 SR14b).
  - The READ and START KEY phrase's record-key-name-1 takes no subscript at COBOL-2002, although its data-name-1 does: a
    record-key-name is qualified only by its file-name (§2002:8.4.1.1.1 Format 6) and names "a record key consisting of the
    concatenation of all occurrences of data-name-2" (§2002:12.3.4.12.3 GR2), no data description entry, while a subscript
    needs one that contains an OCCURS clause (§2002:8.4.1.2.2 SR2) (COBOL2024) <!-- maintainers: `KeyedIoBinder.RecordKeyNameOf` -->.
  - The SEND and RECEIVE statements' data-name operands (§2023:14.9.38.2, §2023:14.9.31.2) exist only in COBOL-2023 (the
    asynchronous messaging facility), so no COBOL-2002 or COBOL-2014 cell applies to them.
  - COBOL-2014 and COBOL-2023: ASSIGN USING (§2014:12.4.4.2 SR7, §2023:12.4.5.2 SR7) and RECORD VARYING DEPENDING ON
    (§2014:13.18.43.2 SR5, §2023:13.18.43.3 SR6) admit it, no rule of either clause refusing a subscript. The other clauses above
    refuse it: COBOL-2014 by "shall not be subscripted" (§2014:13.18.16.2 SR3, §2014:12.4.4.11.2 SR1), COBOL-2023 by "shall not be
    subject to any OCCURS clauses" (§2023:13.18.16.3 SR3, §2023:12.4.5.12.3 SR1) (COBOL2024, COBOL1699).
  - COBOL-2002, COBOL-2014 and COBOL-2023: SELECT WHEN. Its operand is condition-name-1, a user-defined word like
    data-name-n, and no rule of the clause refuses a qualifier or a subscript (§2002:13.16.49.2, §2014:13.18.51.2, §2023:13.18.51.3); a
    condition-name whose conditional variable is a table element shall be subscripted (§2002:8.4.1.2.2 SR5, §2014:8.4.1.2.2 SR5,
    §2023:8.4.2.3.3 SR5).
  - COBOL-85: no clause operand admits it; a data-name "must not be reference-modified, subscripted, or qualified unless
    specifically permitted by the rules of the format" (§1985:III.2 p69).
  **The form of the subscript, clause by clause.** A subscript is "ALL", "arithmetic-expression-1" or "index-name-1 [{+|-}
  integer-1]" (§2002:8.4.1.2.1), and "item identification is done for an identifier as the first step in the evaluation of that
  identifier" (§2002:14.5.4 p2), so where the clause's own rules say when its item is referenced, a subscript of any form is
  evaluated then. §2014:E.2 item 25 confirms that COBOL-2002 admitted such subscripts: "Sufficient rules were not introduced at
  that time to prohibit subscripting, qualification, or both when this would lead to undesirable run time semantics."
  - FILE STATUS and RELATIVE KEY (COBOL-2002): **any subscript form, evaluated at each input-output statement**.
    "the data item referenced by data-name-1 is updated ... when the I-O status associated with that file connector is updated as a
    result of an input-output statement" (§2002:12.3.4.7.3 GR1), and "The relative key data item associated with the execution of
    an input-output statement is the data item referenced by data-name-1" (§2002:12.3.4.13.3 GR2). So each statement stores its
    I-O status into, and reads and sets the relative key in, the element the subscript names when the statement executes, and a
    subscript out of range sets EC-BOUND-SUBSCRIPT there (§2002:8.4.1.2.3 GR2). A START statement's data-name-1 on a relative file
    "shall be the data item specified in the RELATIVE KEY clause" (§2002:14.8.37.2 SR5): written with the same subscripts. Two
    subscripts are the same when they name the same item or value, or, where the subscript is an expression that has to be evaluated
    first (a function, a division, a power), when they are written with the same words <!-- maintainers: `PlaceIdentity.Same`,
    `SubscriptBinder.WrittenIdentity` -->. Every form of subscript is admitted (the bullet "Every subscript form" below). Between
    programs, a status or key item of an EXTERNAL file that has a variable subscript is compared by its external record and width alone.
  - RECORD KEY, ALTERNATE RECORD KEY, the key-level COLLATING SEQUENCE and a READ or START KEY phrase that names a record key
    (COBOL-2002): **each subscript is an integer literal** (COBOL7354). A record key names one place in the record: its "relative
    location within a record shall be the same as that used when the file was created" (§2002:12.3.4.12.3 GR3,
    §2002:12.3.4.5.3 GR3), "The identical byte positions referenced by data-name-1 or data-name-2 in any one record description entry
    are implicitly referenced as keys for all other record description entries of that file" (§2002:12.3.4.12.3 GR4), and a syntax
    rule compares the keys' leftmost byte positions (§2002:12.3.4.5.2 SR4), which only a location fixed when the program is
    compiled lets the compiler do.
    An integer constant-name is that literal in this bullet and the next, "Constant-name-1 may be used anywhere that a format
    specifies a literal of the class and category of constant-name-1" (§2002:13.9.2 SR2, §2014:13.10.2 SR2, §2023:13.10.3 SR2), and so it
    is as the leftmost-position or length of a reference-modified CONTROL operand.
  - SELECT WHEN (COBOL-2002, 2014 and 2023): **each subscript is an integer literal** (COBOL7354). The conditional variables of a file's
    condition-names shall be "defined at the same position in the record" (§2002:13.16.49.2 SR4, §2014:13.18.51.2 SR4,
    §2023:13.18.51.3 SR4), and an element that an item selects at execution has no such position.
  - ASSIGN USING (COBOL-2002, 2014 and 2023): **any subscript form, evaluated at each OPEN, SORT or MERGE**. The
    file connector "is associated with a physical file identified by the content of the data item referenced by data-name-1 in the
    runtime element that executes the OPEN, SORT, or MERGE statement" (§2002:12.3.4.3 GR3b, §2014:12.4.4.3 GR3b, §2023:12.4.5.3 GR3b).
  - RECORD VARYING DEPENDING ON (COBOL-2002, 2014 and 2023): **any subscript form, evaluated at each statement that reads or sets the
    record length**: "During the execution of a RELEASE, REWRITE, or WRITE statement, the number of bytes in the record
    is determined ... by the content of the data item referenced by data-name-1", and "after the successful execution of a READ or
    RETURN statement for the file, the contents of the data item referenced by data-name-1 will indicate the number of bytes in the
    record just read" (§2002:13.16.41.3 GR13a and GR15, §2014:13.18.43.3, §2023:13.18.43.4).
  - PADDING CHARACTER (COBOL-2002): **any subscript form**: the item's value "at the time the OPEN statement that
    creates the file is executed, is used as the value of the padding character" (§2002:12.3.4.10.3 GR3). Wise Owl COBOL's devices
    take no padding character (GR2, section 3.6), so the item is never read.
  - SAME AS (COBOL-2002): **any subscript form, never evaluated**: the clause has the effect "as though the data
    description identified by data-name-1 had been coded in place of the SAME AS clause" (§2002:13.16.47.3 GR1), every occurrence of a
    table element has the one description, so the subscript is checked as a subscript (§2002:8.4.1.2.2) and its value is not read.
  - LINAGE (COBOL-2002): **any subscript form, evaluated only where the operand is read**: "at the completion of an
    OPEN statement with the OUTPUT phrase", during a WRITE ADVANCING PAGE and during a WRITE that causes page overflow (§2002:13.16.32.3
    GR6b). The four operands are read only at those three times, <!-- maintainers: a delegate
    the statement passes to the runtime: `FileRegistrationEmitter.LinageArg`, `LinageControl` --> so an OPEN INPUT or a WRITE that stays on the page identifies no element and
    raises no EC-BOUND-SUBSCRIPT.
  - CONTROL and its TYPE and RESET twins (COBOL-2002): **any subscript form, identified once by each GENERATE and TERMINATE, as its
    first act**. "Subsequent executions of any GENERATE statement for that report automatically test the current value
    of each control data item" (§2002:13.16.15.3 GR3), the GR4a swap restores "the control data items" after the footings, and TERMINATE
    restores them to "the values they had at the start of execution of the TERMINATE statement" (§2002:14.8.42.3 GR3d): the save, the
    test, the swap and the restore address one data item, so a declarative that changes the subscript between them does not move the
    restore. Each subscript that is not a literal is
    evaluated once, after the statement has found the report active and, in a TERMINATE, before GR3a, and its value holds for the rest of the
    statement. <!-- maintainers: `ReportControlModel.Held`, `HeldControlPosition`, `CobolReport.SetControlIdentification`, run in
    `GenerateCore` and `TerminateCore`. --> A TYPE CH/CF or RESET ON operand names the control by the
    same written words (§2002:13.16.55.2 SR10) <!-- maintainers: `ReportControlRef.Subscript` -->. Across GENERATEs with different subscript values the prior
    control saved from one element is compared with another: that is GR3's literal reading, and no rule says otherwise.
  - OCCURS DEPENDING ON (COBOL-2002, the data division's Format 2 and the report writer's Format 3): **any subscript form, read at
    each reference to the table**: "At the time the subject of entry is referenced or any data item subordinate or
    superordinate to the subject of entry is referenced, the value of the data item referenced by data-name-1 shall fall within the
    bounds" (§2002:13.16.36.3 GR7), and a report entry's count is "evaluated just before the processing for the first LINE clause of
    the report group" (GR13). The subscript is read wherever the count is read; a statement that fixes the count for its own execution
    fixes it once. SR18's byte range is tested over the whole extent of the table that holds the count, since any
    occurrence may be the one read. The description of such a record in the external repository cannot name the subscript's item, so it
    gives the table as one whose DEPENDING ON item lies outside the record. <!-- maintainers: `OccursSpec.DependingOccurrence`,
    `PlaceBuilder.ResolveDepending`; `HoldingCounts`, `SendingValueTemp`; `DependingAdmission`; `RepositoryCodec.Table`,
    `OccursRecord.OutsideTheRecord`. -->
  - The item of a run-time subscript may itself be a BY REFERENCE argument, the target of an ADDRESS OF or part of a BASED record; every
    clause above reads it there. <!-- maintainers: A later data-phase pass may still move the item's access path
    into a storage cell. So the procedure phase reads each run-time
    subscript again over the settled storage, with the statement site as its materializer (`ClauseOccurrenceBinder.BindClauseOccurrences`,
    `ClauseOccurrence.Rebind`); a form the data phase cannot read at all waits for that read (`ClauseOccurrence.Pending`). -->
  - **Every subscript form, on every clause above and on FILE STATUS and RELATIVE KEY**: a subscript is an arithmetic
    expression (§2002:8.4.1.2.1) and "the subscript is the result of the evaluation of arithmetic-expression-1" (§2002:8.4.1.2.3 GR1b),
    so a function, a division or a power is evaluated where the clause identifies its operand, each time. The evaluation is part of the statement
    that reads the operand: an input-output statement on the file, a GENERATE or TERMINATE of the report, or a statement that refers to
    the occurs-depending table or to an item subordinate or superordinate to it. An exception condition the evaluation raises is raised
    in that statement, and a RESUME AT NEXT STATEMENT continues after it (§2023:14.9.33.4 GR2 a)). Where a contained program refers to a
    GLOBAL file or table, the subscript is evaluated with the items of the program that declares the clause.
    <!-- maintainers: The subscript binds into the §2023:15.4 temporary through the one expression binder; its steps (the temporary's store and
    any activation) are kept beside the position that reads the temporary (`PositionEvaluated`) and run in a generated member,
    `__ClauseSubscript_n()`, or an OO method's local function (`Lowering.Emit.ClauseSubscriptMembers`). The statement takes the activation
    site a RESUME needs: `FileOperandResolution.ScreenEvaluatedClauseOccurrences`, `ReferenceResolver`,
    `DataNameOccurrences.EvaluatedOdoItems`; `GlobalClauseOccurrences` for a contained program. -->
  <!-- maintainers: Code sites: `SubscriptedClauseOperand` (one row per operand, one cell per edition, each citing its rule), `DataNameOperands.ScreenDataNameShape`,
  `DataNameOperands.ClauseDataNameSubscripted`, `DataNameOccurrences.ResolveClauseOccurrence` (the positions of a subscript of any form,
  `ClauseOccurrence`; `FileModel.AssignUsingOccurrence`, `VaryingDependingOccurrence`, `PaddingCharacterSpec.Occurrence`,
  `LinageOperand.Occurrence`), `DataNameOccurrences.ScreenOperandOccurrence`, `DataNameOccurrences.ScreenClauseOperandOccurrence`,
  `PlaceBuilder.ResolveDepending` (the one place of an OCCURS DEPENDING ON object), `TypeExpansion.ExpandSameAs`,
  `ReportControlOperands.ControlOperandRef`, `PlaceTable.OccurrenceOf`, `RecordLayout.OffsetOf(DataItem, IReadOnlyList<int>)` (a key's
  location), `RecordKey.Names`; pinned by
  `conformance:cases/13.16.15@2002-CONTROL-CLAUSE/pb5602-control-subscripted-2002`,
  `conformance:cases/13.16.15@2002-CONTROL-CLAUSE/pb7522-control-held-2002`,
  `conformance:cases/13.16.15@2002-CONTROL-CLAUSE/pb7522-control-held-bound-2002`,
  `conformance:cases/13.16.15@2002-CONTROL-CLAUSE/pb7522-control-footing-other-subscript`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb7522-odo-varying-subscript-2002`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb7522-odo-count-bound-2002`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb7522-odo-subscript-bound-2002`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb7522-odo-record-varying-subscript-2002`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb7522-report-odo-varying-subscript-2002`,
  `conformance:cases/12.3.4.7@2002-FILE-STATUS-CLAUSE/pb7522-file-status-function-subscript-2002`,
  `conformance:cases/12.3.4.7@2002-FILE-STATUS-CLAUSE/pb7522-file-status-division-subscript-2002`,
  `conformance:cases/12.3.4.7@2002-FILE-STATUS-CLAUSE/pb7522-file-status-cell-subscript-2002`,
  `conformance:cases/12.3.4.7@2002-FILE-STATUS-CLAUSE/pb7522-clause-subscript-resume-2002`,
  `conformance:cases/12.3.4.13@2002-RELATIVE-KEY-CLAUSE/pb7522-relative-key-function-subscript-2002`,
  `conformance:cases/12.3.4.13@2002-RELATIVE-KEY-CLAUSE/pb7522-relative-key-division-subscript-2002`,
  `conformance:cases/12.4.5-File-control/pb7522-assign-using-function-subscript`,
  `conformance:cases/12.4.5-File-control/pb7522-assign-using-division-subscript`,
  `conformance:cases/13.18.43-RECORD/pb7522-record-depending-function-subscript`,
  `conformance:cases/13.18.43-RECORD/pb7522-record-depending-division-subscript`,
  `conformance:cases/13.16.32@2002-LINAGE-CLAUSE/pb7522-linage-function-subscript-2002`,
  `conformance:cases/13.16.32@2002-LINAGE-CLAUSE/pb7522-linage-division-subscript-2002`,
  `conformance:cases/13.16.15@2002-CONTROL-CLAUSE/pb7522-control-function-subscript-2002`,
  `conformance:cases/13.16.15@2002-CONTROL-CLAUSE/pb7522-control-division-subscript-2002`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb7522-odo-function-subscript-2002`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb7522-odo-division-subscript-2002`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb7522-odo-record-function-subscript-2002`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb7522-odo-record-division-subscript-2002`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb7522-report-odo-function-subscript-2002`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb7522-report-odo-division-subscript-2002`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb7522-odo-cell-subscript-2002`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb7522-method-odo-subscript-2002`,
  `conformance:cases/12.3.4.13@2002-RELATIVE-KEY-CLAUSE/pb5602-relative-key-file-status-subscripted-2002`,
  `conformance:cases/12.3.4.7@2002-FILE-STATUS-CLAUSE/pb7510-file-status-varying-subscript-2002`,
  `conformance:cases/12.3.4.7@2002-FILE-STATUS-CLAUSE/pb7510-file-status-subscript-bound-2002`,
  `conformance:cases/12.3.4.7@2002-FILE-STATUS-CLAUSE/pb7510-file-status-subscript-global-2002`,
  `conformance:cases/12.3.4.13@2002-RELATIVE-KEY-CLAUSE/pb7510-relative-key-varying-subscript-2002`,
  `conformance:cases/12.3.4.13@2002-RELATIVE-KEY-CLAUSE/pb7510-relative-key-subscript-bound-2002`,
  `conformance:cases/12.3.4.12@2002-RECORD-KEY-CLAUSE/pb5602-indexed-keys-subscripted-2002`,
  `conformance:cases/12.3.4.6@2002-COLLATING-SEQUENCE-CLAUSE/pb5602-collating-key-subscripted-2002`,
  `conformance:cases/12.4.5-File-control/pb6993_assign_using_subscripted`,
  `conformance:cases/12.4.5-File-control/pb7522-assign-using-varying-subscript`,
  `conformance:cases/12.4.5-File-control/pb7522-assign-using-subscript-bound`,
  `conformance:cases/13.18.43-RECORD/pb6993_record_depending_subscripted`,
  `conformance:cases/13.18.43-RECORD/pb7522-record-depending-varying-subscript`,
  `conformance:cases/13.18.43-RECORD/pb7522-record-depending-subscript-bound`,
  `conformance:cases/12.3.4.10@2002-PADDING-CHARACTER-CLAUSE/pb7522-padding-varying-subscript-2002`,
  `conformance:cases/13.16.47@2002-SAME-AS-CLAUSE/pb7522-same-as-varying-subscript-2002`,
  `conformance:cases/13.3.5@2002-SORT-MERGE-FILE-DESCRIPTION-ENTRY/pb5658_sd_depending_subscripted`,
  `conformance:cases/13.16.32@2002-LINAGE-CLAUSE/pb5658_linage_subscripted`,
  `conformance:cases/13.16.32@2002-LINAGE-CLAUSE/pb7522-linage-varying-subscript-2002`,
  `conformance:cases/13.16.32@2002-LINAGE-CLAUSE/pb7522-linage-subscript-bound-2002`,
  `conformance:cases/13.16.32@2002-LINAGE-CLAUSE/pb7522-linage-subscript-global-2002`,
  `conformance:cases/12.3.4.10@2002-PADDING-CHARACTER-CLAUSE/pb5658_padding_subscripted`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb5658_odo_subscripted`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb5658_report_odo_subscripted`,
  `conformance:cases/13.16.47@2002-SAME-AS-CLAUSE/pb5658_same_as_subscripted` and the refusals
  `conformance:cases/14.8.36@2002-SORT-STATEMENT/pb5658_sort_table_key_subscripted` and
  `conformance:cases/14.8.29@2002-READ-STATEMENT/pb5658_read_record_key_name_subscripted` and
  `conformance:cases/14.8.37@2002-START-STATEMENT/pb7510-start-key-other-relative-subscript`,
  `conformance:cases/13.16.47@2002-SAME-AS-CLAUSE/pb7522-same-as-varying-subscript-refused` (2014, 2023) and
  `conformance:cases/13.18.43-RECORD/pb7522-record-depending-subscript-refused-85` (85). -->
