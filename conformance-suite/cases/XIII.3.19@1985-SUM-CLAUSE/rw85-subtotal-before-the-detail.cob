      *>--- conformance-case
      *> id: rw85-subtotal-before-the-detail
      *> rules: [1985-GR-XIII.3.19.4-7, 1985-GR-XIII.3.20.4-11]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.19.4 GR7: subtotalling is accomplished "after any
      *> control break processing but before processing of the detail
      *> report group" (§1985:XIII.3.20.4 GR11 a.). The USE procedure
      *> of the detail is part of that processing, so it finds the
      *> addend of its own GENERATE statement in the sum counter: 5,
      *> and 5 + 7 = 12. Fails if the addend is added after the detail
      *> (0 and 5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AR05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85AR05.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-AMT     PIC 99.
       01  WS-TOTAL   PIC 999.
       01  WS-TOTAL-X REDEFINES WS-TOTAL PIC X(3).
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       01  TYPE CF FINAL LINE PLUS 1.
           02  TOT COLUMN 1 PIC 999 SUM WS-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE BEFORE REPORTING DE-1.
       D-1-P.
           MOVE TOT TO WS-TOTAL.
           DISPLAY "SUM AT THE DETAIL " WS-TOTAL-X.
       END DECLARATIVES.
       M-1 SECTION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 5 TO WS-AMT.
           GENERATE DE-1.
           MOVE 7 TO WS-AMT.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
