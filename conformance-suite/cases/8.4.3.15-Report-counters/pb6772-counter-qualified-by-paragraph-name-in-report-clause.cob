*>--- conformance-case
*> id: pb6772-counter-qualified-by-paragraph-name-in-report-clause
*> rules: [SR-8.4.2.2.3-9, SR-8.4.3.15.3-2]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6772. ISO 8.4.2.2.3 SR9: LINE-COUNTER is qualified by a report-name. MAIN-PARA is a paragraph-name, so the
      *> reference in the report group's SOURCE clause is refused with COBOL2729, worded as a procedure-name that cannot qualify
      *> LINE-COUNTER rather than as a GLOBAL report-scope fault.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6772N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb6772n1.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE LINE-COUNTER OF MAIN-PARA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO WS-X.
           STOP RUN.
