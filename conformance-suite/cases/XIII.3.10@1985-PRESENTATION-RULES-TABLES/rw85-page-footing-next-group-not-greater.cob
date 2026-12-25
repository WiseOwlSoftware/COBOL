      *>--- conformance-case
      *> id: rw85-page-footing-next-group-not-greater
      *> rules: [1985-GR-XIII.3.10.9-4]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the integers of the PAGE clause, the LINE NUMBER
      *>    clauses and the NEXT GROUP clauses are in the source"}
      *> control: rw85-page-footing-next-group-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.9 GR4 a.: the NEXT GROUP integer of a page
      *> footing "must be greater than the line number on which the
      *> final print line of the page footing report group is
      *> presented", and "must not be greater than the line number
      *> specified by integer-1 of the PAGE clause." The footing is on
      *> lines 16 and 17, and the integer is 17. Fails if the integer is
      *> compared with the first line of the footing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RC03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RC03.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 8
           LAST DETAIL 12 FOOTING 14.
       01  DE-1 TYPE DE LINE PLUS 1
           NEXT GROUP 14.
           02  COLUMN 1 PIC XX VALUE "DE".
       01  DE-2 TYPE DE LINE PLUS 1
           NEXT GROUP 8.
           02  COLUMN 1 PIC XX VALUE "D2".
       01  TYPE PF
<<         NEXT GROUP 17.
           02  LINE 16.
               03  COLUMN 1 PIC XX VALUE "PF".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC XX VALUE "P2".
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
