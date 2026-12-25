      *>--- conformance-case
      *> id: rw85-line-counter-as-an-addend
      *> rules: [1985-GR-XIII.1.2.3-p1, 1985-SR-XIII.3.5.6-2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the clause of the Report Section that names the
      *>    special register is in the source"}
      *> control: rw85-special-registers-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.1.2.3: "LINE-COUNTER may be referenced only in the
      *> SOURCE clause of the Report Section and in Procedure Division
      *> statements" (§1985:XIII.3.5.6 SR2). The marked line names it
      *> in a SUM clause. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85RR03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85RR03.TXT".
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
<<             SUM LINE-COUNTER.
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
