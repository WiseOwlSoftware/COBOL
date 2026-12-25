      *>--- conformance-case
      *> id: rw85-special-registers-ok
      *> rules: [1985-GR-XIII.1.2.2-p1, 1985-GR-XIII.1.2.3-p1,
      *>    1985-SR-XIII.1.2.4-p1, 1985-SR-XIII.3.5.6-2,
      *>    1985-SR-IV.4.3.8.1-L2.9]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of the rw85- tests that name it: the program
      *> refers to LINE-COUNTER and PAGE-COUNTER in the Procedure
      *> Division and changes PAGE-COUNTER, and the subscripts, the SUM
      *> operand and the control in the Report Section are data items
      *> of Working-Storage. The first detail is on line 3 (FIRST
      *> DETAIL), and the sum counter has the 3 of WS-AMT. The flagged
      *> tests change one clause or statement each.
      *> R1 is the only report of the program, so LINE-COUNTER needs no
      *> qualifier in the Procedure Division (§1985:IV.4.3.8.1 SRL2.9).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RR00.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RR00.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LETTERS PIC X(5) VALUE "ABCDE".
       01  WS-TABLE REDEFINES WS-LETTERS.
           02  TB     PIC X OCCURS 5.
       01  WS-K       PIC 9 VALUE 2.
       01  WS-AMT     PIC 9 VALUE 3.
       01  WS-W       PIC 9(6).
       01  WS-W-X REDEFINES WS-W PIC X(6).
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL WS-K
           PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15 FOOTING 18.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X
               SOURCE TB (WS-K).
       01  TYPE CF FINAL LINE PLUS 1.
           02  SC COLUMN 1 PIC 99
               SUM WS-AMT.
           02  COLUMN 5 PIC X
               SOURCE TB (WS-AMT).
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO WS-W.
           DISPLAY "LINE-COUNTER " WS-W-X.
           MOVE 7 TO PAGE-COUNTER.
           MOVE PAGE-COUNTER TO WS-W.
           DISPLAY "PAGE-COUNTER " WS-W-X.
           MOVE SC TO WS-W.
           DISPLAY "SUM COUNTER  " WS-W-X.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
