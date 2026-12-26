      *>--- conformance-case
      *> id: 2002-GR-8_5_4-5-2
      *> rules: [2002-GR-8.5.4-5, 2014-GR-8.5.4-6, GR-8.5.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.5.4 GR5 (Data description and representation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZLFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 3.
       01 G.
          05 C PIC X OCCURS 0 TO 5 TIMES DEPENDING ON CNT.
       01 NX PIC N(3) USAGE NATIONAL VALUE N"ABC".
       01 AX PIC X(3).
       PROCEDURE DIVISION.
           MOVE "XYZ" TO G
           MOVE 0 TO CNT
           IF FUNCTION LENGTH(FUNCTION NATIONAL-OF(G)) = 0
               DISPLAY "LEN 0"
           ELSE
               DISPLAY "LEN NOT 0"
           END-IF
           MOVE FUNCTION NATIONAL-OF(G) TO NX
           MOVE FUNCTION DISPLAY-OF(NX) TO AX
           DISPLAY "[" AX "]"
           STOP RUN.
