
- **D-CLAUSE-SUBSCRIPT — a data-name-n clause operand may be subscripted wherever its clause's own rule refuses no subscript, at
  COBOL-2002, COBOL-2014 and COBOL-2023, and each subscript is an integer literal (§2002:5.1.3, §2023:5.2.4,
  PB6984)**: §2002:5.1.3 lists, as an operand, "a) User-defined word, including qualification and subscription if
  needed", §2023:5.2.4 reads "User-defined word, including qualification and subscripting if needed", and §2014:E.2 item 25 states
  the default outright: "wherever data-name-n appears in a general format, it may be subscripted, qualified, or both", restricted
  only where "Syntax rules have been added to specific syntactic structures". A table element reference shall be subscripted
  (§2002:8.4.1.2.2 SR5, §2023:8.4.2.3.3 SR5), so where a clause's rule refuses no subscript, `RELATIVE KEY IS RK(2)` (2002) or
  `ASSIGN USING F-NAME(2)` (2002, 2014, 2023) is the way a table element is named, and §2023:8.4.2.3.3 SR2/SR3/SR5 and
  §2023:8.4.2.3.4 GR2 (their 2002 and 2014 counterparts §2002:8.4.1.2.2, §2014:8.4.1.2.2 and §2002:8.4.1.2.3, §2014:8.4.1.2.3) judge the subscripts (COBOL2096, COBOL2097,
  COBOL2270, COBOL7355).
  **Edition scope, clause by clause** (the determination with its citations: `kb/Work/PB6984`):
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
    number" (§2002:14.8.36.3 GR18), and a subscript would name the key data item of one element. **WiseOwl COBOL refuses it at
    COBOL-2002** (COBOL2024), as COBOL-2014 and COBOL-2023 do in words (§2014:14.9.36.2 SR14b, §2023:14.9.40.3 SR14b).
  - The READ and START KEY phrase's record-key-name-1 takes no subscript at COBOL-2002, although its data-name-1 does: a
    record-key-name is qualified only by its file-name (§2002:8.4.1.1.1 Format 6) and names "a record key consisting of the
    concatenation of all occurrences of data-name-2" (§2002:12.3.4.12.3 GR2), no data description entry, while a subscript
    needs one that contains an OCCURS clause (§2002:8.4.1.2.2 SR2) (COBOL2024, `KeyedIoBinder.RecordKeyNameOf`).
  - The SEND and RECEIVE statements' data-name operands (§2023:14.9.38.2, §2023:14.9.31.2) exist only in COBOL-2023 (the
    asynchronous messaging facility), so no COBOL-2002 or COBOL-2014 cell applies to them.
  - COBOL-2014 and COBOL-2023: ASSIGN USING (§2014:12.4.4.2 SR7, §2023:12.4.5.2 SR7) and RECORD VARYING DEPENDING ON
    (§2014:13.18.43.2 SR5, §2023:13.18.43.3 SR6) admit it, no rule of either clause refusing a subscript. The other clauses above
    refuse it: COBOL-2014 by "shall not be subscripted" (§2014:13.18.16.2 SR3, §2014:12.4.4.11.2 SR1), COBOL-2023 by "shall not be
    subject to any OCCURS clauses" (§2023:13.18.16.3 SR3, §2023:12.4.5.12.3 SR1) (COBOL2024, COBOL1699).
  - COBOL-85: no clause operand admits it; a data-name "must not be reference-modified, subscripted, or qualified unless
    specifically permitted by the rules of the format" (§1985:III.2 p69).
  **The form of the subscript is WiseOwl COBOL's determination**: the standard leaves open whether it may be an expression whose
  value is read at run time. The key, status and control clauses identify ONE data item whose place is fixed when the program is
  compiled — a record key's "relative location within a record shall be the same as that used when the file was created"
  (§2002:12.3.4.12.3 GR3), a control's prior control has "the same data description as the corresponding data item"
  (§2002:13.16.15.3 GR3), and the clause's reference modifier already takes integer literals (§2002:13.16.15.2 SR4). ASSIGN USING
  and RECORD DEPENDING ON name the item whose content the runtime reads at an OPEN or at each record transfer, and the binder
  carries that item as one place the same way. **WiseOwl COBOL requires each subscript to be an integer literal** (COBOL7354 for
  a data-name, an index-name, an arithmetic expression, ALL or the figurative ZERO). Rejected: a run-time subscript, which
  would make the key's, the status's, the control's, the assignment's or the length register's location a run-time quantity the
  connector registration and the prior-control save have no place for.
  Code sites: `SubscriptedClauseOperand` (one row per operand, one cell per edition, each citing its rule), `DataBinder.ScreenDataNameShape`,
  `DataBinder.ClauseDataNameSubscripted`, `DataBinder.ScreenOperandOccurrence`, `DataBinder.ScreenClauseOperandOccurrence`,
  `PlaceBuilder.ResolveDepending` (the one place of an OCCURS DEPENDING ON object), `TypeExpansion.ExpandSameAs`,
  `ReportControlOperands.ControlOperandRef`, `PlaceTable.OccurrenceOf`, `RecordLayout.OffsetOf(DataItem, IReadOnlyList<int>)` (a key's
  location), `RecordKey.Names`; pinned by
  `conformance:cases/13.16.15@2002-CONTROL-CLAUSE/pb5602-control-subscripted-2002`,
  `conformance:cases/12.3.4.13@2002-RELATIVE-KEY-CLAUSE/pb5602-relative-key-file-status-subscripted-2002`,
  `conformance:cases/12.3.4.12@2002-RECORD-KEY-CLAUSE/pb5602-indexed-keys-subscripted-2002`,
  `conformance:cases/12.3.4.6@2002-COLLATING-SEQUENCE-CLAUSE/pb5602-collating-key-subscripted-2002`,
  `conformance:cases/12.4.5-File-control/pb6993_assign_using_subscripted` and
  `conformance:cases/13.18.43-RECORD/pb6993_record_depending_subscripted`,
  `conformance:cases/13.3.5@2002-SORT-MERGE-FILE-DESCRIPTION-ENTRY/pb5658_sd_depending_subscripted`,
  `conformance:cases/13.16.32@2002-LINAGE-CLAUSE/pb5658_linage_subscripted`,
  `conformance:cases/12.3.4.10@2002-PADDING-CHARACTER-CLAUSE/pb5658_padding_subscripted`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb5658_odo_subscripted`,
  `conformance:cases/13.16.36@2002-OCCURS-CLAUSE/pb5658_report_odo_subscripted`,
  `conformance:cases/13.16.47@2002-SAME-AS-CLAUSE/pb5658_same_as_subscripted` and the refusals
  `conformance:cases/14.8.36@2002-SORT-STATEMENT/pb5658_sort_table_key_subscripted` and
  `conformance:cases/14.8.29@2002-READ-STATEMENT/pb5658_read_record_key_name_subscripted`.
