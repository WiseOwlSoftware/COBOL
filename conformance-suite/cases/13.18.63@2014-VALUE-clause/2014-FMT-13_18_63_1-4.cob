      *>--- conformance-case
      *> id: 2014-FMT-13_18_63_1-4
      *> rules: [2014-FMT-13.18.63.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.63.1 (VALUE clause). A refusal: the rule forbids
      *> line 21 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL9700 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r45 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:13.18.63.1 - Format 4 (report-section) is VALUE IS or
      *> VALUES ARE and { literal-1 } ... only; §2014:13.15.1 gives
      *> the report group description entry the report-section format.
      *> IN alphabet-name-1 belongs to Formats 3 and 5: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N2ALP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RF1 ASSIGN TO "N2ALP.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD RF1 REPORT IS RP1.
       REPORT SECTION.
       RD RP1.
       01 DL TYPE DETAIL.
           02 LINE PLUS 1.
               03 COLUMN NUMBERS ARE 1 5 PIC X
                  VALUE "A" IN AL1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RF1
           INITIATE RP1
           GENERATE DL
           TERMINATE RP1
           CLOSE RF1
           DISPLAY "END"
           STOP RUN.
