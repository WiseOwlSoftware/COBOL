      *>--- conformance-case
      *> id: 2014-GR-8_6_4-p3
      *> rules: [2014-GR-8.6.4-p3, GR-8.6.5-p3, 2002-GR-8.6.4-p3,
      *>    2002-GR-14.5.2.1.2.1-L2.4, 2014-GR-14.6.2.1.2.1-L2.4,
      *>    GR-14.6.2.3.2-L2.5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:8.6.4 p3 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r29 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBP"
           CALL "SUBP"
           CANCEL "SUBP"
           CALL "SUBP"
           CALL "INITP"
           CALL "INITP"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WT PIC X(4) VALUE "WWWW".
       01 WB PIC X(4) BASED.
       PROCEDURE DIVISION.
           IF ADDRESS OF WB = NULL
               DISPLAY "SUB NULL"
           ELSE
               DISPLAY "SUB HELD " WB
           END-IF
           SET ADDRESS OF WB TO ADDRESS OF WT
           GOBACK.
       END PROGRAM SUBP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITP IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IT PIC X(4) VALUE "IIII".
       01 IB PIC X(4) BASED.
       PROCEDURE DIVISION.
           IF ADDRESS OF IB = NULL
               DISPLAY "INIT NULL"
           ELSE
               DISPLAY "INIT HELD " IB
           END-IF
           SET ADDRESS OF IB TO ADDRESS OF IT
           GOBACK.
       END PROGRAM INITP.
