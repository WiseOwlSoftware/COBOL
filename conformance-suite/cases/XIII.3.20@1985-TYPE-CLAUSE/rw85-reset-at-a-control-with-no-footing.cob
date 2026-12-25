      *>--- conformance-case
      *> id: rw85-reset-at-a-control-with-no-footing
      *> rules: [1985-GR-XIII.3.20.4-10, 1985-GR-XIII.3.19.4-10, 1985-GR-XIII.3.19.4-12]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.20.4 GR10: "even though no control footing report
      *> group has been defined for a given control data-name", the
      *> reset of the sum counters (f.) is still executed "if a RESET
      *> phrase within the report description specifies that control
      *> data-name." The report has a footing for the minor control KB
      *> alone, with RESET ON KA. Each detail adds 5. The break of KB
      *> alone does not reset (005, then 010); the break of KA does, so
      *> the last footing has 005. Fails if the counter is reset at
      *> each footing (005 each time) or never (015 at the end).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AR07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85AR07.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  KA         PIC X VALUE "1".
       01  KB         PIC X VALUE "1".
       01  WS-AMT     PIC 9 VALUE 5.
       01  WS-TOTAL   PIC 999.
       01  WS-TOTAL-X REDEFINES WS-TOTAL PIC X(3).
       REPORT SECTION.
       RD  R1 CONTROLS ARE KA KB.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       01  CF-B TYPE CF KB LINE PLUS 1.
           02  TOT-B COLUMN 1 PIC 999 SUM WS-AMT
               RESET ON KA.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE BEFORE REPORTING CF-B.
       D-1-P.
           MOVE TOT-B TO WS-TOTAL.
           DISPLAY "FOOTING OF KB " WS-TOTAL-X.
       END DECLARATIVES.
       M-1 SECTION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE "2" TO KB.
           GENERATE DE-1.
           MOVE "2" TO KA.
           MOVE "3" TO KB.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
