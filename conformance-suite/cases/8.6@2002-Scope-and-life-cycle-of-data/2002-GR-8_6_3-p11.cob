      *>--- conformance-case
      *> id: 2002-GR-8_6_3-p11
      *> rules: [2002-GR-8.6.3-p11, GR-8.6.4-p11, 2014-GR-8.6.3-p11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.6.3 p11 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBP"
           CALL "SUBP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAG PIC X VALUE "Y".
       01 N PIC 9 VALUE 0.
       01 TBL.
          05 ELEM PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           IF FLAG = "Y"
               MOVE "N" TO FLAG
               SET IX TO 3
           ELSE
               SET N TO IX
               MOVE N TO N-E
               DISPLAY N-E
           END-IF
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
