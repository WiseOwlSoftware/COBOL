      *>--- conformance-case
      *> id: 2002-GR-8_6_3-p11-2
      *> rules: [2002-GR-8.6.3-p11, 2014-GR-8.6.3-p11]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.3 p11 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           CALL "REC" USING DEPTH
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REC RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TBL.
          05 WE PIC X OCCURS 5 TIMES INDEXED BY WX.
       01 NEXT-D PIC 9.
       01 OUT-N PIC 9.
       LOCAL-STORAGE SECTION.
       01 LS-V PIC 9.
       01 LS-TBL.
          05 LE PIC X OCCURS 5 TIMES INDEXED BY LX.
       LINKAGE SECTION.
       01 D PIC 9.
       PROCEDURE DIVISION USING D.
           MOVE D TO LS-V
           SET LX TO D
           SET WX TO D
           IF D > 1
               SUBTRACT 1 FROM D GIVING NEXT-D
               CALL "REC" USING NEXT-D
           END-IF
           SET OUT-N TO LX
           DISPLAY "LV=" LS-V " LX=" OUT-N
           SET OUT-N TO WX
           DISPLAY "WX=" OUT-N
           GOBACK.
       END PROGRAM REC.
