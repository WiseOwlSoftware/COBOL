      *>--- conformance-case
      *> id: rw85-alphanumeric-value-numeric
      *> rules: [1985-GR-XIII.3.22.4-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE and the literal are in one entry of the
      *>    source"}
      *> control: rw85-sign-and-value-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.22.4 GR1 b.: if the category of the item is
      *> alphanumeric, "literal-1 in the VALUE clause must be a
      *> nonnumeric literal." The marked literal of an alphanumeric
      *> item is numeric. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RV03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RV03.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       01  WS-V    PIC S99 VALUE -12.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC S99 SIGN LEADING SEPARATE
               SOURCE WS-V.
           02  COLUMN 5 PIC 99 VALUE 12.
<<         02  COLUMN 9 PIC XX VALUE 12.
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
