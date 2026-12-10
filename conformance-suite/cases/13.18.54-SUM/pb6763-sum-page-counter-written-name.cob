*>--- conformance-case
*> id: pb6763-sum-page-counter-written-name
*> rules: [SR-13.18.54.3-6]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6763. ISO 13.18.54.3 SR6: an identifier in an arithmetic-expression
      *> SUM addend may not reference an entry of the report section, and
      *> 8.4.3.15.3 SR1 allows PAGE-COUNTER there only in a SOURCE clause.  The refusal
      *> (COBOL2144) names the counter as written, 'PAGE-COUNTER OF R1', not with
      *> its words run together.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6763P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "pb6763P.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORTS ARE R1.
       WORKING-STORAGE SECTION.
       01 WAMT PIC 99 VALUE 5.
       REPORT SECTION.
       RD R1 CONTROL IS FINAL
           PAGE LIMIT 20 LINES.
       01 D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 99 SOURCE WAMT.
       01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05 SC COLUMN 1 PIC 999 SUM WAMT + PAGE-COUNTER OF R1.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
