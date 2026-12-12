      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3766-contained-assign-using-nearer-report-entry-hides-global-data-items
      *> rules: [GR-8.4.6.2.1-3, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3766 finisher (the merge with PB3767): the ASSIGN ... USING arm of
      *> pb3767-local-report-entry-nearer-than-ambiguous-global-data-items. 8.4.6.2.1 rule 3a: "If the name is
      *> declared in source element B, the item in source element B is the referenced item". The container
      *> PB3766C declares PV twice, under the GLOBAL records G1 and G2; the contained INNER declares its own
      *> report entry PV, so the ASSIGN ... USING clause of INNER names that entry, not either global data item,
      *> and 13.8.6.2.3 bars "any clauses in any other section of the data division" from referring to a report
      *> item: COBOL5092. The two farther data items are no ambiguity of this reference. Before the fix the arm
      *> (DataBinder.ResolveAssignUsing) counted the data items first and told COBOL1639 "does not uniquely identify": PB3766 made a
      *> container's GLOBAL data items reach a contained program's own data division clauses, and only the
      *> procedure division and FILE STATUS arms read PB3767's one order. The refusal now applies the order itself.
      *> This test can fail in one way: the ambiguity among the container's global items (COBOL1639) hides the
      *> nearer report entry. The sibling without the global items is pb3768-assign-using-names-report-item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3766C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1 GLOBAL.
           05  PV PIC 9(2).
       01  G2 GLOBAL.
           05  PV PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNER".
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb3766c.rpt".
           SELECT DAT ASSIGN USING PV.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       FD  DAT.
       01  DAT-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 1.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC 99 SOURCE W.
       PROCEDURE DIVISION.
       SHOW.
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM PB3766C.
      *>--- test
      *> id: pb3766-contained-file-status-nearer-report-entry-hides-global-data-items
      *> rules: [GR-8.4.6.2.1-3, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3766 finisher (the merge with PB3767): the FILE STATUS arm of
      *> pb3767-local-report-entry-nearer-than-ambiguous-global-data-items. 8.4.6.2.1 rule 3a: "If the name is
      *> declared in source element B, the item in source element B is the referenced item". The container
      *> PB3766B declares PV twice, under the GLOBAL records G1 and G2; the contained INNER declares its own
      *> report entry PV, so the FILE STATUS clause of INNER names that entry, not either global data item,
      *> and 13.8.6.2.3 bars "any clauses in any other section of the data division" from referring to a report
      *> item: COBOL5092. The two farther data items are no ambiguity of this reference. Before the fix the arm
      *> (DataBinder.ResolveClauseOperand) counted the data items first and told COBOL1639 "does not uniquely identify": PB3766 made a
      *> container's GLOBAL data items reach a contained program's own data division clauses, and only the
      *> procedure division and FILE STATUS arms read PB3767's one order. The refusal now applies the order itself.
      *> This test can fail in one way: the ambiguity among the container's global items (COBOL1639) hides the
      *> nearer report entry. The sibling without the global items is pb3766-contained-file-status-names-global-report-item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3766B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1 GLOBAL.
           05  PV PIC 9(2).
       01  G2 GLOBAL.
           05  PV PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNER".
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb3766b.rpt".
           SELECT DAT ASSIGN TO "pb3766b.dat" FILE STATUS IS PV.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       FD  DAT.
       01  DAT-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 1.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC 99 SOURCE W.
       PROCEDURE DIVISION.
       SHOW.
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM PB3766B.
      *>--- test
      *> id: pb3766-contained-odo-nearer-report-entry-hides-global-data-items
      *> rules: [GR-8.4.6.2.1-3, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3766 finisher (the merge with PB3767): the OCCURS ... DEPENDING ON arm of
      *> pb3767-local-report-entry-nearer-than-ambiguous-global-data-items. 8.4.6.2.1 rule 3a: "If the name is
      *> declared in source element B, the item in source element B is the referenced item". The container
      *> PB3766E declares PV twice, under the GLOBAL records G1 and G2; the contained INNER declares its own
      *> report entry PV, so the OCCURS ... DEPENDING ON clause of INNER names that entry, not either global data item,
      *> and 13.8.6.2.3 bars "any clauses in any other section of the data division" from referring to a report
      *> item: COBOL5092. The two farther data items are no ambiguity of this reference. Before the fix the arm
      *> (the data-division OCCURS ... DEPENDING ON lookup) counted the data items first and told COBOL1639 "does not uniquely identify": PB3766 made a
      *> container's GLOBAL data items reach a contained program's own data division clauses, and only the
      *> procedure division and FILE STATUS arms read PB3767's one order. The refusal now applies the order itself.
      *> This test can fail in one way: the ambiguity among the container's global items (COBOL1639) hides the
      *> nearer report entry. The sibling without the global items is pb3766-contained-odo-names-global-report-item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3766E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1 GLOBAL.
           05  PV PIC 9(2).
       01  G2 GLOBAL.
           05  PV PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNER".
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb3766e.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 1.
       01  T.
           05  E PIC X OCCURS 1 TO 9 DEPENDING ON PV.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC 99 SOURCE W.
       PROCEDURE DIVISION.
       SHOW.
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM PB3766E.
      *>--- test
      *> id: pb3766-contained-record-key-nearer-report-entry-hides-global-data-items
      *> rules: [GR-8.4.6.2.1-3, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3766 finisher (the merge with PB3767): the RECORD KEY arm of
      *> pb3767-local-report-entry-nearer-than-ambiguous-global-data-items. 8.4.6.2.1 rule 3a: "If the name is
      *> declared in source element B, the item in source element B is the referenced item". The container
      *> PB3766D declares PV twice, under the GLOBAL records G1 and G2; the contained INNER declares its own
      *> report entry PV, so the RECORD KEY clause of INNER names that entry, not either global data item,
      *> and 13.8.6.2.3 bars "any clauses in any other section of the data division" from referring to a report
      *> item: COBOL5092. The two farther data items are no ambiguity of this reference. Before the fix the arm
      *> (the record-key resolver InRecords) counted the data items first and told COBOL1639 "does not uniquely identify": PB3766 made a
      *> container's GLOBAL data items reach a contained program's own data division clauses, and only the
      *> procedure division and FILE STATUS arms read PB3767's one order. The refusal now applies the order itself.
      *> This test can fail in one way: the ambiguity among the container's global items (COBOL1639) hides the
      *> nearer report entry. The sibling without the global items is pb3768-record-key-names-report-item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3766D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1 GLOBAL.
           05  PV PIC 9(2).
       01  G2 GLOBAL.
           05  PV PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNER".
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb3766d.rpt".
           SELECT DAT ASSIGN TO "pb3766d.dat"
               ORGANIZATION IS INDEXED RECORD KEY IS PV.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       FD  DAT.
       01  DAT-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 1.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC 99 SOURCE W.
       PROCEDURE DIVISION.
       SHOW.
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM PB3766D.
      *>--- test
      *> id: pb3767-local-report-entry-nearer-than-ambiguous-global-data-items
      *> rules: [GR-8.4.6.2.1-3, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3767 review round 1 (R1-1). 8.4.6.2.1 rule 3a: "If the name is declared in source element B, the item
      *> in source element B is the referenced item", and a name a container declares GLOBAL is a global name of the
      *> contained program only when the contained program does not declare it. OUTERP declares PV twice, under the
      *> GLOBAL records G1 and G2; the contained INNER declares its own report entry PV, so MOVE PV TO W in INNER
      *> refers to that entry, not to either global data item, and 13.8.6.2.3 bars the procedure division from
      *> referring to a report item ("Report items shall not be accessed or referred to by ... any other procedure
      *> division statements"): COBOL5092. The two farther data items are no ambiguity of this reference. The counterpart,
      *> two data items of the SAME source element as the report entry, is
      *> pb3767-ambiguous-reference-sharing-a-report-entry-spelling (COBOL1639). This test can fail in one way: the
      *> ambiguity among the container's global items (COBOL1639) hides the nearer report entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3767C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1 GLOBAL.
           05  PV PIC X(3).
       01  G2 GLOBAL.
           05  PV PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNER".
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb3767c.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "ABC".
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC X(3) SOURCE W.
       PROCEDURE DIVISION.
       SHOW.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           MOVE PV TO W.
           TERMINATE R-1.
           CLOSE RPT.
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM PB3767C.
      *>--- test
      *> id: pb4196-contained-condition-name-nearer-report-entry-hides-global-condition-name
      *> rules: [GR-8.4.6.2.1-3, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4196, the condition-name arm. A condition-name is a user-defined name 8.4.6.2.1 ranks like a data-name:
      *> "If the name is declared in source element B, the item in source element B is the referenced item". OUTERP declares
      *> the condition-name CN under its GLOBAL item G1 (8.4.6.2.2: "All condition-names associated with a global name
      *> are global names"); the contained INNER declares its own report entry CN, so IF CN in INNER names
      *> that entry, and 13.8.6.2.3 bars the procedure division from referring to a report item: COBOL5092. This test can
      *> fail in one way: G1's condition-name CN is tested, and the program compiles and takes the container's answer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4196C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1 GLOBAL PIC X VALUE "Y".
           88  CN VALUE "Y".
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNER".
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb4196c.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 1.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  CN COLUMN 1 PIC 99 SOURCE W.
       PROCEDURE DIVISION.
       SHOW.
           IF CN
               DISPLAY "COND"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM PB4196C.
      *>--- test
      *> id: pb4196-contained-constant-nearer-report-entry-hides-global-constant
      *> rules: [GR-8.4.6.2.1-3, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4196 (branch review R1-1). 8.4.6.2.1 rule 3a: "If the name is declared in source element B, the item in
      *> source element B is the referenced item", and a name a container declares GLOBAL is a global name of the contained
      *> program only when the contained program does not declare it. The constant-name form of
      *> pb4196-contained-reference-nearer-report-entry-hides-global-data-item: OUTERP declares the GLOBAL constant PV (13.10,
      *> a word that stands for the literal 5); the contained INNER declares its own report entry PV in its REPORT SECTION,
      *> so MOVE PV TO W in INNER refers to that entry, not to the container's constant, and 13.8.6.2.3 bars the procedure
      *> division from referring to a report item: COBOL5092. This test can fail in one way: the constant lookup
      *> (DataBinder.DeclaredNearerThan) is not asked where the report entry is declared, and MOVE PV TO W moves the
      *> container's 5 as if INNER had no PV of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4196E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PV CONSTANT GLOBAL AS 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNER".
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb4196e.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 1.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC 99 SOURCE W.
       PROCEDURE DIVISION.
       SHOW.
           MOVE PV TO W.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM PB4196E.
      *>--- test
      *> id: pb4196-contained-data-item-nearer-than-global-report-entry
      *> rules: [GR-8.4.6.2.1-3, SR-13.8.6.2.3-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB4196, the counterpart of pb4196-contained-reference-nearer-report-entry-hides-global-data-item. OUTERP
      *> declares its report R-1 GLOBAL (13.18.27.3 SR1 e), so the report entry PV under DET-1 is a global name of the
      *> contained INNER (13.18.27.4 GR1: "All data-names subordinate to a global name are global names"). INNER declares
      *> its own data item PV, and 8.4.6.2.1 rule 3a ("If the name is declared in source element B, the item in source
      *> element B is the referenced item") makes MOVE PV TO W2 in INNER read INNER's PV, 7, and not the container's report
      *> entry, which 13.8.6.2.3 would bar the procedure division from naming. W2, a two-digit unsigned item, receives 7
      *> and DISPLAY, through a zero-suppressing edited item, shows " 7". This test can fail in one way: the farther report entry is taken, and the
      *> program is refused with COBOL5092.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4196E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb4196e.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT GLOBAL REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 1.
       REPORT SECTION.
       RD  R-1 GLOBAL PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC 99 SOURCE W.
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNER".
           EXIT PROGRAM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PV PIC 99 VALUE 7.
       01  W2 PIC 99 VALUE 1.
       01  W2-E PIC Z9.
       PROCEDURE DIVISION.
       SHOW.
           MOVE PV TO W2.
           MOVE W2 TO W2-E
           DISPLAY W2-E.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM PB4196E.
      *>--- test
      *> id: pb4196-contained-file-status-nearer-report-entry-hides-global-data-item
      *> rules: [GR-8.4.6.2.1-3, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4196, the data division clause arm. OUTERP declares ONE two-character item PV, under the GLOBAL record
      *> G1: a legal FILE STATUS item (12.4.5.8.3 SR2). The contained INNER declares its own report entry PV, and rule 3a of
      *> 8.4.6.2.1 ("If the name is declared in source element B, the item in source element B is the referenced item")
      *> makes FILE STATUS IS PV in INNER name that entry, which 13.8.6.2.3 bars every clause of a data division section
      *> other than the report section from naming ("Report items shall not be accessed or referred to by any clauses in
      *> any other section of the data division"): COBOL5092. This test can fail in one way: the lone GLOBAL data item is
      *> taken as the file status item and the program compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4196B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1 GLOBAL.
           05  PV PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNER".
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb4196b.rpt".
           SELECT DAT ASSIGN TO "pb4196b.dat" FILE STATUS IS PV.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       FD  DAT.
       01  DAT-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 1.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC 99 SOURCE W.
       PROCEDURE DIVISION.
       SHOW.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM PB4196B.
      *>--- test
      *> id: pb4196-contained-index-name-nearer-report-entry-hides-global-index-name
      *> rules: [GR-8.4.6.2.1-3, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4196, the index-name arm. 8.4.6.2.3 gives an index-name the scope of the data-name that names its table,
      *> so PV, written INDEXED BY under the GLOBAL table T1 of OUTERP, is a global name of the contained INNER, and 8.4.6.2.1
      *> rule 3a ("If the name is declared in source element B, the item in source element B is the referenced item")
      *> ranks it against the report entry PV that INNER declares: the entry is the referenced item, and SET PV UP BY 1
      *> in INNER names a report item, which 13.8.6.2.3 bars: COBOL5092. This test can fail in one way: the container's
      *> index-name PV is stepped, and the program compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4196D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 GLOBAL.
           05  E1 PIC X OCCURS 3 INDEXED BY PV.
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNER".
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb4196d.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 1.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC 99 SOURCE W.
       PROCEDURE DIVISION.
       SHOW.
           SET PV UP BY 1.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM PB4196D.
      *>--- test
      *> id: pb4196-contained-reference-nearer-report-entry-hides-global-data-item
      *> rules: [GR-8.4.6.2.1-3, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4196. 8.4.6.2.1 rule 3a: "If the name is declared in source element B, the item in source element B is
      *> the referenced item", and a name a container declares GLOBAL is a global name of the contained program only when
      *> the contained program does not declare it. OUTERP declares ONE data item PV, under the GLOBAL record G1; the
      *> contained INNER declares its own report entry PV in its REPORT SECTION, so MOVE PV TO W in INNER refers to that
      *> entry, not to G1's PV, and 13.8.6.2.3 bars the procedure division from referring to a report item ("Report items
      *> shall not be accessed or referred to by any clauses in any other section of the data division or by any other
      *> procedure division statements"): COBOL5092. The two-item
      *> form of the same test is pb3767-local-report-entry-nearer-than-ambiguous-global-data-items. This test can fail in
      *> one way: the lone GLOBAL data item is taken without asking where the report entry is declared, and MOVE PV TO W
      *> reads another program's data.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4196A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1 GLOBAL.
           05  PV PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNER".
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb4196a.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 1.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC 99 SOURCE W.
       PROCEDURE DIVISION.
       SHOW.
           MOVE PV TO W.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM PB4196A.
      *>--- test
      *> id: pb4196-contained-report-entry-hides-global-report-sum-counter
      *> rules: [GR-8.4.6.2.1-3, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB4196 (branch review R1-1). 8.4.6.2.1 rule 3a: "If the name is declared in source element B, the item in
      *> source element B is the referenced item", and a name a container declares GLOBAL is a global name of the contained
      *> program only when the contained program does not declare it. The sum-counter form of
      *> pb4196-contained-reference-nearer-report-entry-hides-global-data-item: the GLOBAL report R-0 of PB4196F has the sum
      *> counter PV (13.18.54.4 GR5: "the data-name is the name of the sum counter", and 13.14.4 1) makes a GLOBAL report's
      *> sum counters global), which 13.8.6.2.3 1) lets a procedure division inspect. The contained INNER declares its own
      *> report entry PV in its REPORT SECTION, so MOVE PV TO W in INNER refers to that entry, not to the container's sum
      *> counter, and 13.8.6.2.3 bars the procedure division from referring to a report item: COBOL5092. This test can fail
      *> in one way: the sum-counter lookup is not asked where the nearer report entry is declared, and MOVE PV TO W reads
      *> the container's counter as if INNER had no PV of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4196F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FL ASSIGN TO "pb4196f-out.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FL GLOBAL REPORT IS R-0.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3 GLOBAL.
       REPORT SECTION.
       RD  R-0 GLOBAL CONTROL FINAL PAGE LIMIT IS 10 LINES.
       01  DET-0 TYPE DE LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE N.
       01  TOT-0 TYPE CF FINAL LINE PLUS 1.
           05  PV COLUMN 1 PIC 99 SUM N.
       PROCEDURE DIVISION.
       MAIN.
           CALL "INNER".
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb4196f.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 1.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC 99 SOURCE W.
       PROCEDURE DIVISION.
       SHOW.
           MOVE PV TO W.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM PB4196F.
