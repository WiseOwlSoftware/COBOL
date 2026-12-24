      *>--- conformance-case
      *> id: 2014-SR-13_14_2-2
      *> rules: [2014-SR-13.14.2-2]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.14.2 SR2 (Report description entry). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUTF ASSIGN TO "rdrev.txt".
       DATA DIVISION.
       FILE SECTION.
       FD OUTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 PC-E PIC Z9.
       REPORT SECTION.
       RD R1
           PAGE LIMIT 20 LINES
           CONTROL IS FINAL
           CODE IS "XX"
           IS GLOBAL.
       01 DET TYPE DE.
           02 LINE PLUS 1.
               03 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           OPEN OUTPUT OUTF
           INITIATE R1
           GENERATE DET
           MOVE PAGE-COUNTER TO PC-E
           DISPLAY "PAGE " PC-E
           TERMINATE R1
           CLOSE OUTF
           STOP RUN.
