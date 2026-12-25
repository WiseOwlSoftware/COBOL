      *>--- conformance-case
      *> id: rw85-report-footing-second-line-past-the-page
      *> rules: [1985-GR-XIII.3.10.10-2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the integers of the PAGE clause and the LINE NUMBER
      *>    clauses are in the source"}
      *> control: rw85-second-lines-of-heading-and-footing-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.10 GR2: "The last line number on which the
      *> report footing report group can be presented is the line
      *> number specified by integer-1 of the PAGE clause", here 20.
      *> The first line of the footing is 19, its second line is 21.
      *> Fails if a compiler compares only the first LINE NUMBER
      *> clause with the limit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607RFF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M607RFF.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 8
           LAST DETAIL 12 FOOTING 14.
       01  TYPE RH.
           02  LINE 6.
               03  COLUMN 1 PIC X VALUE "H".
           02  LINE 7.
               03  COLUMN 1 PIC X VALUE "I".
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE RF.
           02  LINE 19.
               03  COLUMN 1 PIC X VALUE "F".
<<         02  LINE 21.
               03  COLUMN 1 PIC X VALUE "G".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "LINE-COUNTER " WS-LC-X.
           TERMINATE R1.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY "AT THE END " WS-LC-X.
           CLOSE PRT.
           STOP RUN.
