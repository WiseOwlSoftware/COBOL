      *>--- conformance-case
      *> id: 2014-FMT-13_18_63_1-2
      *> rules: [2014-FMT-13.18.63.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.63.1 (VALUE clause). A refusal: the rule forbids
      *> line 18 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL9700 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r45 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:13.18.63.1 - Format 4 (report-section) is VALUE IS or
      *> VALUES ARE and { literal-1 } ... only; §2014:13.15.1 gives
      *> the report group description entry the report-section format.
      *> WHEN SET TO FALSE belongs to Format 3: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N2FAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RF1 ASSIGN TO "N2FAL.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD RF1 REPORT IS RP1.
       REPORT SECTION.
       RD RP1.
       01 DL TYPE DETAIL.
           02 LINE PLUS 1.
               03 COLUMN NUMBERS ARE 1 5 PIC X
                  VALUE "A" WHEN SET TO FALSE IS "B".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RF1
           INITIATE RP1
           GENERATE DL
           TERMINATE RP1
           CLOSE RF1
           DISPLAY "END"
           STOP RUN.
