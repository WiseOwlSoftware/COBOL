*>--- conformance-case
*> id: pb6762-linage-counter-qualified-by-paragraph-name
*> rules: [SR-8.4.2.2.3-8, SR-8.4.3.14.3-3]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6762 - ISO 8.4.3.14 general format: LINAGE-COUNTER is qualified by a file-name (8.4.2.2.3 SR8). MAIN-PARA is a paragraph-name,
      *> so the reference is refused with COBOL0863, worded as a procedure-name that cannot qualify LINAGE-COUNTER rather than as a
      *> GLOBAL file-scope fault.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6762N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb6762n1a.txt".
           SELECT P2 ASSIGN TO "pb6762n1b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
       FD  P2 LINAGE IS 10 LINES.
       01  P2-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE LINAGE-COUNTER OF MAIN-PARA TO WS-X.
           STOP RUN.
