*>--- conformance-case
*> id: pb6488-s1-global-clause-repeated-2002
*> rules: [FMT-13.14.2]
*> source-format: free
*> portable: unverified
*>---
*> A REPEATED GLOBAL CLAUSE CITES THE RD GENERAL FORMAT OF THE EDITION COMPILED AT (kb/Work PB6488). §2002:13.12.1's format prints IS GLOBAL in its own bracket with no ellipsis, so it is written at most once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S1GLOBALCLAUSERE2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "P6488S1GLOBALCLAUSERE2002.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 IS GLOBAL IS GLOBAL PAGE LIMIT IS 20 LINES.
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
