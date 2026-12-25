      *>--- conformance-case
      *> id: rw85-suppressed-footing-is-reset
      *> rules: [1985-GR-XIII.3.20.4-10, 1985-GR-XIII.3.19.4-10]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.20.4 GR10 d.: "If a SUPPRESS statement has been
      *> executed or if the report group is not printable", the sum
      *> counters are still reset (f.), after they were rolled forward
      *> (b.). The first footing of KA is suppressed: its counter was
      *> 5, and the second footing has 7, not 12. Both were rolled
      *> forward, so the footing of FINAL has 12. Fails if a suppressed
      *> footing is not reset (12), or is not rolled forward (7 in the
      *> footing of FINAL).
      *> A suppressed footing is not presented: before the footing of
      *> FINAL two details and one footing of KA are on the page, so
      *> LINE-COUNTER is 3, and 4 if the first footing was printed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AR06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85AR06.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  KA         PIC X VALUE "1".
       01  WS-AMT     PIC 99.
       01  WS-TIMES   PIC 9 VALUE ZERO.
       01  WS-LC      PIC Z.
       01  WS-TOTAL   PIC 999.
       01  WS-TOTAL-X REDEFINES WS-TOTAL PIC X(3).
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL KA.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       01  CF-A TYPE CF KA LINE PLUS 1.
           02  TOT-A COLUMN 1 PIC 999 SUM WS-AMT.
       01  CF-F TYPE CF FINAL LINE PLUS 1.
           02  TOT-F COLUMN 1 PIC 999 SUM TOT-A.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE BEFORE REPORTING CF-A.
       D-1-P.
           MOVE TOT-A TO WS-TOTAL.
           DISPLAY "FOOTING OF KA    " WS-TOTAL-X.
           ADD 1 TO WS-TIMES.
           IF WS-TIMES = 1
               SUPPRESS PRINTING.
       D-2 SECTION.
           USE BEFORE REPORTING CF-F.
       D-2-P.
           MOVE TOT-F TO WS-TOTAL.
           DISPLAY "FOOTING OF FINAL " WS-TOTAL-X.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LINES PRINTED    " WS-LC.
       END DECLARATIVES.
       M-1 SECTION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 5 TO WS-AMT.
           GENERATE DE-1.
           MOVE "2" TO KA.
           MOVE 7 TO WS-AMT.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
