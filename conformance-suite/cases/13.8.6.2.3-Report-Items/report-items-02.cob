      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1046-global-report-item-referenced-in-contained-program
      *> rules: [SR-13.15.3-7, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB1046. 13.18.27.4 GR1: "All data-names subordinate to a global name are global names", so under
      *> RD R-1 GLOBAL the contained program INNER can name PV, a printable item of the container's report. That makes
      *> the name referenceable, not the reference legal: 13.8.6.2.3 closes the procedure division's access to report
      *> items to the sum counters and the DETAIL groups GENERATE names, and PV is neither. DISPLAY PV in INNER is
      *> refused as COBOL5092 (it used to be COBOL1639 "'PV' is not defined"). The control is
      *> pb1046_report_sum_counter_in_contained_program, where INNER alters a sum counter of the same GLOBAL report.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1046R3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1046r3.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT GLOBAL REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "ABC".
       REPORT SECTION.
       RD  R-1 GLOBAL PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC X(3) SOURCE W.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           CALL "INNER".
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
       SHOW.
           DISPLAY PV.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM PB1046R3.
      *>--- test
      *> id: pb1046-report-item-as-occurs-depending-object
      *> rules: [SR-13.15.3-7, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB1046. 13.8.6.2.3 bars "any clauses in any other section of the data division" from accessing or
      *> referring to a report item. The OCCURS ... DEPENDING ON clause of the working-storage table TAB names CNT,
      *> a printable item of the report section: refused as COBOL5092 where it used to be COBOL0851
      *> "data-name-1 is not defined", false about a name the report section declares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1046R5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1046r5.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  TAB.
           05  ELT PIC X OCCURS 1 TO 5 TIMES DEPENDING ON CNT.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  CNT COLUMN 1 PIC 9 SOURCE N.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
      *>--- test
      *> id: pb1046-report-item-referenced-by-file-status
      *> rules: [SR-13.15.3-7, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB1046. 13.8.6.2.3 bars "any clauses in any other section of the data division" from accessing or
      *> referring to a report item, not only the procedure division's statements. The FILE STATUS clause of the data
      *> file DAT names ST, a printable item of the report section: refused as COBOL5092 where it used to be
      *> COBOL1639 "the clause's data-name references no data item - no declaration in this source element gives
      *> the name 'ST'", false about a name the report section declares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1046R4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1046r4.rpt".
           SELECT DAT ASSIGN TO "pb1046r4.dat" FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       FD  DAT.
       01  DAT-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  W PIC XX VALUE "00".
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  ST COLUMN 1 PIC XX SOURCE W.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
      *>--- test
      *> id: pb3766-contained-file-status-names-global-report-item
      *> rules: [SR-13.15.3-7, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3766. 13.18.27.4 GR1: "All data-names subordinate to a global name are global names", so under
      *> RD R-1 GLOBAL the contained program INNER can name PV, a printable item of the container's report. That
      *> makes the name referenceable, not the reference legal: 13.8.6.2.3 bars "any clauses in any other section
      *> of the data division" from accessing or referring to a report item. The FILE STATUS clause of INNER's own
      *> file DAT names PV: refused as COBOL5092. It was told COBOL1639 "the clause's data-name references no
      *> data item - no declaration in this source element gives the name 'PV'", false about a name the
      *> container's report declares, because the container's GLOBAL reports were inherited only after INNER's
      *> data division had bound. The twin pb1046-global-report-item-referenced-in-contained-program is the
      *> procedure division arm.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3766A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb3766a.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT GLOBAL REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC X(2) VALUE "00".
       REPORT SECTION.
       RD  R-1 GLOBAL PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC XX SOURCE W.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           CALL "INNER".
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DAT ASSIGN TO "pb3766a.dat" FILE STATUS IS PV.
       DATA DIVISION.
       FILE SECTION.
       FD  DAT.
       01  DAT-REC PIC X(3).
       PROCEDURE DIVISION.
       SHOW.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM PB3766A.
      *>--- test
      *> id: pb3766-contained-odo-names-global-report-item
      *> rules: [SR-13.15.3-7, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3766, the OCCURS ... DEPENDING ON arm of pb3766-contained-file-status-names-global-report-item.
      *> Under RD R-1 GLOBAL the contained program INNER can name PN (13.18.27.4 GR1), but 13.8.6.2.3 bars "any
      *> clauses in any other section of the data division" from referring to a report item. The working-storage
      *> table TB of INNER names PN as its OCCURS ... DEPENDING ON object: refused as COBOL5092. It was told
      *> COBOL0851 "data-name-1 is not defined", false about a name the container's report declares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3766B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb3766b.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT GLOBAL REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 3.
       REPORT SECTION.
       RD  R-1 GLOBAL PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PN COLUMN 1 PIC 9 SOURCE W.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           CALL "INNER".
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  ELT PIC X OCCURS 1 TO 5 TIMES DEPENDING ON PN.
       PROCEDURE DIVISION.
       SHOW.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM PB3766B.
      *>--- test
      *> id: pb3768-assign-using-names-report-item
      *> rules: [SR-13.15.3-7, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3768. 13.8.6.2.3 bars "any clauses in any other section of the data division" from accessing or
      *> referring to a report item, and 13.15.3 SR7 says the data-name of a report group entry "shall not be
      *> referenced in any other way" than the listed ones. The ASSIGN ... USING clause of the data file DAT names
      *> PN, a printable item of the report section: refused as COBOL5092. It was told COBOL1810 "shall reference
      *> an alphanumeric data item and no such data item is described" (12.4.5.2 SR7), false about a name the
      *> report section declares. The sibling arms are pb1046-report-item-referenced-by-file-status and
      *> pb3768-record-key-names-report-item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3768A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb3768a.rpt".
           SELECT DAT ASSIGN USING PN.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       FD  DAT.
       01  DAT-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "ABC".
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PN COLUMN 1 PIC X(3) SOURCE W.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
      *>--- test
      *> id: pb3768-record-key-names-report-item
      *> rules: [SR-13.15.3-7, SR-13.8.6.2.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3768, the RECORD KEY sibling of pb3768-assign-using-names-report-item (found by its sweep of the
      *> file-control clauses that name a data item). 13.8.6.2.3 bars "any clauses in any other section of the data
      *> division" from referring to a report item. The RECORD KEY clause of the indexed file DAT names PV, a
      *> printable item of the report section: refused as COBOL5092. It was told COBOL0863 "references nothing
      *> described in this program" (12.4.5.12.3 SR2), false about a name the report section declares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3768B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb3768b.rpt".
           SELECT DAT ASSIGN TO "pb3768b.dat"
               ORGANIZATION IS INDEXED RECORD KEY IS PV.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       FD  DAT.
       01  DAT-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "ABC".
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC X(3) SOURCE W.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
      *>--- test
      *> id: pb1046-report-item-referenced-in-procedure-division
      *> rules: [SR-13.15.3-7, SR-13.8.6.2.3-1, SR-13.8.6.2.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1046. 13.8.6.2.3: "Report items shall not be accessed or referred to by any clauses in any other
      *> section of the data division or by any other procedure division statements, except in the following cases:
      *> 1) Sum counters may be inspected or altered in the procedure division. 2) Report groups of type DETAIL are
      *> accessed by the GENERATE statement." PV is a printable item (SOURCE W), not a sum counter, so MOVE PV TO W
      *> is refused; 13.15.3 SR7 says the same of the entry's data-name: "The data-name shall not be referenced in any
      *> other way". The program used to draw COBOL1639 "'PV' is not defined - no declaration in this source
      *> element gives the name 'PV'", false about a name the report section declares; it now draws COBOL5092,
      *> which cites the two rules. The control (the same report with the permitted references only) is
      *> pb1046_report_sum_counter_in_contained_program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1046R1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1046r1.rpt".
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
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           MOVE PV TO W.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
      *>--- test
      *> id: pb1046-report-group-referenced-in-procedure-division
      *> rules: [SR-13.15.3-7, SR-13.8.6.2.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1046. 13.8.6.2.3 2): "Report groups of type DETAIL are accessed by the GENERATE statement." That is
      *> the only procedure division access a report group has, and 13.15.3 SR7 lists the others (a USE BEFORE
      *> REPORTING statement, as a qualifier for a SUM counter, in the UPON phrase of the SUM clause, or as an operand
      *> in a SUM clause): "The data-name shall not be referenced in any other way". DISPLAY DET-1 names the group in a
      *> way none of them admits, qualified by its report-name or not, so it is refused as COBOL5092 - not as
      *> COBOL1639 "'DET-1' is not defined", which was false: the report section declares it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1046R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1046r2.rpt".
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
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-1.
           DISPLAY DET-1 OF R-1.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
      *>--- test
      *> id: pb5310-sum-counter-as-occurs-depending-object
      *> rules: [SR-13.8.6.2.3-1]
      *>---
      *> kb/Work PB5310 - from ISO/IEC 1989:2002 (13.7.5.1.3; 2023
      *> 13.8.6.2.3) "Report items shall not be accessed or referred to by
      *> any clauses in any other section of the data division", save that
      *> "Sum counters may be inspected or altered in the procedure
      *> division". The working-storage OCCURS DEPENDING ON below names the
      *> sum counter KTOT, so it is refused (COBOL5092) from 2002. At 85
      *> the rule is 1985:XIII.3.9.3 SR10d's alone, which admits a sum
      *> counter: XIII.3.9@1985-REPORT-GROUP-DESCRIPTION-ENTRY/
      *> pb5310_sum_counter_occurs_depending_object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5310B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "pb5310b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-V PIC 9 VALUE 2.
       01  TAB.
           05  TE PIC X OCCURS 1 TO 9 TIMES DEPENDING ON KTOT.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL PAGE LIMIT 20 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE W-V.
       01  CFG TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  KTOT COLUMN 1 PIC 9(3) SUM W-V.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb882_report_sum_counter_identity
      *> rules: [SR-13.8.6.2.3-1, GR-13.18.54.4-1, GR-13.18.54.4-5, GR-13.18.54.4-12]
      *> accept: [85, 2002]
      *>---
      *> ⛔ A SUM COUNTER'S IDENTITY IS ITS ENTRY, AND ITS DATA-NAME IS A NAME THE PROCEDURE DIVISION MAY USE
      *> (kb/Work PB882 × PB840).  Two rules of one clause, and both of them used to be wrong.
      *>
      *> (1) THE IDENTITY.  ISO 13.18.54.4 GR1: "Each entry containing a SUM clause establishes an independent
      *> sum counter and size error indicator."  EACH ENTRY — so two entries that spell their data-name the same
      *> way still have two counters.  The source below is conforming: 8.4.2.2.1's uniqueness requirement bites on
      *> a REFERENCE ("a statement shall contain a reference that uniquely identifies that resource"), and neither
      *> CF-T is referenced anywhere.  WiseOwl COBOL keyed its counters by that data-name, so the second registration
      *> destroyed the first and BOTH printable faces rendered the second counter: `0022  0022` printed where the
      *> standard owes `0011  0022`.
      *>
      *> (2) THE NAME.  ISO 13.18.54.4 GR5: "If a data-name immediately follows the level number in the entry
      *> containing the SUM clause, the data-name is the name of the sum counter, not the name of the associated
      *> printable item, if any."  GR12: "It is permissible for procedure division statements to alter the content
      *> of sum counters."  ALTERING presupposes REFERENCING, so the counter's data-name belongs in the source
      *> element's name space; `MOVE 500 TO CF-U` used to draw COBOL1639 'is not defined'.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  One detail, one CONTROL FOOTING FINAL, one GENERATE, one TERMINATE.
      *> 13.18.54.4 GR2 sets every counter to zero at the INITIATE; GR7 c) 1) accumulates each addend "whenever any
      *> GENERATE statement is executed for the current report", i.e. once here; 14.9.46.4 GR2 produces the CONTROL
      *> FOOTING FINAL during the TERMINATE, and GR4 moves each counter to its printable item.
      *>   CF-T at COLUMN 1  SUM WS-A  — 0 + 11                                              => 0011
      *>   CF-T at COLUMN 7  SUM WS-B  — its OWN counter (GR1), 0 + 22                       => 0022
      *>   CF-U at COLUMN 13 SUM WS-A  — altered to 500 after the INITIATE (GR12), + 11       => 0511
      *> WS-SEEN is CF-U read AFTER the TERMINATE.  GR2's second sentence resets a counter "at the end of the
      *> processing of the report group in which it is printed", and that group was just produced, so the counter
      *> reads 0 (shown " 0") — a value the rule fixes, not a measurement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB882SCI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb882sci.txt".
           SELECT CHK ASSIGN TO "pb882sci.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-SCI.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF   PIC X     VALUE "N".
       01  WS-A     PIC 99    VALUE 11.
       01  WS-B     PIC 99    VALUE 22.
       01  WS-SEEN  PIC 99    VALUE 99.
       01  WS-I     PIC 99    VALUE 0.
       01  WS-LINE  PIC X(30) VALUE SPACES.
       01  WS-SEEN-E PIC Z9.
       REPORT SECTION.
       RD  R-SCI CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  CFG TYPE IS CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  CF-T COLUMN 1  PIC 9999 SUM WS-A.
               03  CF-T COLUMN 7  PIC 9999 SUM WS-B.
               03  CF-U COLUMN 13 PIC 9999 SUM WS-A.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-SCI.
           MOVE 500 TO CF-U.
           GENERATE DET.
           TERMINATE R-SCI.
           MOVE CF-U TO WS-SEEN.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           MOVE WS-SEEN TO WS-SEEN-E
           DISPLAY "SEEN=[" WS-SEEN-E "]".
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM PB882SCI.
      *>--- test
      *> id: pb1046_report_sum_counter_in_contained_program
      *> rules: [SR-13.8.6.2.3-1, SR-13.8.6.2.3-2, SR-13.15.3-7, GR-13.18.54.4-12]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB1046, the control of its negatives. 13.8.6.2.3 admits exactly two accesses to a report item outside
      *> the report section: 1) "Sum counters may be inspected or altered in the procedure division" and 2) "Report
      *> groups of type DETAIL are accessed by the GENERATE statement". Under RD R-1 GLOBAL (13.18.27.4 GR1: "All
      *> data-names subordinate to a global name are global names") the contained program INNER may do both, so the
      *> program is conforming and prints 0100:
      *>   - 13.18.54.4 GR2: "The sum counter is set to zero ... when the INITIATE statement for the current report
      *>     is executed", and the outer program INITIATEs R-1 before the CALL, so TOT is 0 when INNER starts;
      *>   - INNER's ADD 100 TO TOT alters the sum counter (GR12: "It is permissible for procedure division statements
      *>     to alter the content of sum counters"), 100, and MOVE TOT TO OUT-VAL reads it, so DISPLAY OUT-VAL shows 0100;
      *>   - INNER's GENERATE DET-1 then prints the detail to the report file (no standard output).
      *> The printable item PV, in the same line, is never referenced from the procedure division.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1046C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1046c.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT GLOBAL REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "ABC".
       01  N PIC 9(3) VALUE 7.
       REPORT SECTION.
       RD  R-1 GLOBAL PAGE LIMIT IS 10 LINES.
       01  DET-1 TYPE DE LINE PLUS 1.
           05  PV COLUMN 1 PIC X(3) SOURCE W.
           05  TOT COLUMN 6 PIC 9(4) SUM N.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           CALL "INNER".
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OUT-VAL PIC 9(4).
       PROCEDURE DIVISION.
       SHOW.
           ADD 100 TO TOT.
           MOVE TOT TO OUT-VAL.
           DISPLAY OUT-VAL.
           GENERATE DET-1.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM PB1046C.
