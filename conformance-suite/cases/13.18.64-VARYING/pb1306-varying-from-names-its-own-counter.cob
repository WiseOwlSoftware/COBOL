*>--- conformance-case
*> id: pb1306-varying-from-names-its-own-counter
*> rules: [SR-13.18.64.3-3, 2014-SR-13.18.64.2-3,
*>    2002-SR-13.16.62.2-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: report_varying_from_names_no_counter_of_its_clause
*> requires: [A.4.11]
*> source-format: free
*>---
      *> kb/Work PB1306 - ISO 13.18.64.3 SR3: "Data-name-1 shall not be referenced in arithmetic-expression-1 of the same
      *> VARYING clause, but may be referenced in arithmetic-expression-2 of the same VARYING clause or in
      *> arithmetic-expression-1 or arithmetic-expression-2 of a VARYING clause in a subordinate entry."
      *> FROM K defines K from itself. COBOL1559. (The BY form, `BY K`, is the legal half - see
      *> conformance:cases/8.4.2.2-Qualification/pb1306_varying_scope.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1306N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1306n4.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC 9 OCCURS 3 TIMES STEP 3 *> <<
                   VARYING K FROM K SOURCE K.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DET-A.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
