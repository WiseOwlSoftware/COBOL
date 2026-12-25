      *>--- conformance-case
      *> id: rw85-suppressed-group-with-next-group
      *> rules: [1985-GR-XIII.4.6.4-3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.6.4 GR3: SUPPRESS inhibits the presentation of
      *> the print lines, the processing of the LINE clauses and of the
      *> NEXT GROUP clause, and the adjustment of LINE-COUNTER. DA is
      *> on line 3 (FIRST DETAIL). DS is suppressed, and has LINE PLUS
      *> 2 and NEXT GROUP PLUS 5: LINE-COUNTER stays 3, and the next DA
      *> is on line 4. Fails if one of the two clauses is processed.
      *> DS has a second line, LINE PLUS 1: the rule inhibits "all LINE
      *> clauses in the report group", so LINE-COUNTER is 4 if the
      *> first line alone is suppressed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AR03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85AR03.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       01  WS-PG   PIC 99.
       01  WS-PG-X REDEFINES WS-PG PIC XX.
       01  WS-WHAT PIC X(4).
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES FIRST DETAIL 3.
       01  DA TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       01  DS TYPE DE NEXT GROUP PLUS 5.
           02  LINE PLUS 2.
               03  COLUMN 1 PIC X VALUE "S".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "T".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE BEFORE REPORTING DS.
       D-1-P.
           SUPPRESS PRINTING.
       END DECLARATIVES.
       M-1 SECTION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           MOVE "DA" TO WS-WHAT.
           PERFORM SHOW-PLACE.
           GENERATE DS.
           MOVE "DS" TO WS-WHAT.
           PERFORM SHOW-PLACE.
           GENERATE DA.
           MOVE "DA" TO WS-WHAT.
           PERFORM SHOW-PLACE.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
       SHOW-PLACE.
           MOVE PAGE-COUNTER TO WS-PG.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY WS-WHAT " PAGE " WS-PG-X " LINE " WS-LC-X.
