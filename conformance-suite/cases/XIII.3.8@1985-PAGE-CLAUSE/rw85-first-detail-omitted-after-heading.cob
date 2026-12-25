      *>--- conformance-case
      *> id: rw85-first-detail-omitted-after-heading
      *> rules: [1985-GR-XIII.3.8.4-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.8.4 GR2 b.: "If the FIRST DETAIL phrase is
      *> omitted, a value equal to integer-2 is given to integer-3."
      *> HEADING is 3, so the first body group is on line 3
      *> (§1985:XIII.3.10.8 GR4 b.). Fails if FIRST DETAIL is taken as
      *> 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AR02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85AR02.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 3 LAST DETAIL 15.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LINE-COUNTER " WS-LC-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
