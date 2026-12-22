*>--- conformance-case
*> id: pb6488-s1-page-limit-over-9999-2014
*> rules: [SR-13.18.39.3-5, 2014-SR-13.18.39.2-5]
*> source-format: free
*> portable: unverified
*>---
*> A PAGE LIMIT OVER 9999 CITES THE RULE OF THE EDITION COMPILED AT (kb/Work PB6488). §2014:13.18.39.2 SR5: "Integer-1 shall not exceed 9999."
*> The page limit is 10000; the message names this edition's own clause, never the 2023 one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S1PAGELIMITOVER92014.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "P6488S1PAGELIMITOVER92014.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10000 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
