      *>--- conformance-case
      *> id: rw85-sign-and-value-ok
      *> rules: [1985-SR-XIII.3.17.3-1, 1985-GR-XIII.3.17.4-1,
      *>    1985-GR-XIII.3.22.4-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of rw85-sign-without-s, rw85-numeric-value-
      *> nonnumeric and rw85-alphanumeric-value-numeric: the SIGN
      *> clause applies to an item with S in its PICTURE, and each
      *> literal is of the category of its item. The one detail is on
      *> line 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RV00.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RV00.TXT".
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
           02  COLUMN 9 PIC XX VALUE "12".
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
