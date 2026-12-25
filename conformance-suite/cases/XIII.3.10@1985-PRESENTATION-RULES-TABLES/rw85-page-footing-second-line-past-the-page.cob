      *>--- conformance-case
      *> id: rw85-page-footing-second-line-past-the-page
      *> rules: [1985-GR-XIII.3.10.9-2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the integers of the PAGE clause and the LINE NUMBER
      *>    clauses are in the source"}
      *> control: rw85-page-footing-second-line-past-the-page-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.9 GR2: "The last line number on which the
      *> page footing report group can be presented is the line
      *> number specified by integer-1 of the PAGE clause", here 12.
      *> The first line of the footing is 11, its second line is 11 +
      *> 2 = 13. Fails if a compiler compares only the first LINE
      *> NUMBER clause with the limit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607PFF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M607PFF.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 12 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 8 FOOTING 9.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE PF.
           02  LINE 11.
               03  COLUMN 1 PIC X VALUE "F".
<<         02  LINE PLUS 2.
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
