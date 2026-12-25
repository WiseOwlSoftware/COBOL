      *>--- conformance-case
      *> id: controls-second-operand-subscripted
      *> rules: [2014-SR-13.18.16.2-3, SR-13.18.16.3-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: controls-two-operands-without-a-subscript
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.16.2 SR3: "Data-name-1 shall not be subscripted."
      *> §2023:13.18.16.3 SR3: "Data-name-1 shall not be subject to any
      *> OCCURS clauses." The general format repeats data-name-1; K, the
      *> first, is an ordinary item and CT, the second, is an element of a
      *> table. Fails if only the first operand is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLSCND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "CTLSCND.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  K PIC X VALUE "K".
       01  CG.
           05  CT PIC X OCCURS 3 TIMES.
       REPORT SECTION.
<<     RD  R1 CONTROLS ARE K CT(2).
       01  TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
