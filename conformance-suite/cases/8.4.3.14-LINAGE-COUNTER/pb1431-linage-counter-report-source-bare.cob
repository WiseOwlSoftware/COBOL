*>--- conformance-case
*> id: pb1431-linage-counter-report-source-bare
*> rules: [SR-8.4.3.14.3-1, 2014-SR-8.4.2.14.2-1, 2014-GR-13.18.34.3-7]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB1431 - 8.4.3.14.3 SR1: "LINAGE-COUNTER may be referenced only in procedure division statements."
      *> The bare SOURCE LINAGE-COUNTER OF LPF is the identifier form of the same position and is refused by the
      *> same rule, under COBOL2904 and not under a COBOL0899 "does not resolve" sentence about another rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1431BAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb1431bar.lst".
           SELECT RPT-F ASSIGN TO "pb1431bar.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 5 LINES.
       01  LREC PIC X(10).
       FD  RPT-F REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DETAIL LINE 3.
           05  COLUMN 1 PIC 99 SOURCE LINAGE-COUNTER OF LPF.
       PROCEDURE DIVISION.
           STOP RUN.
