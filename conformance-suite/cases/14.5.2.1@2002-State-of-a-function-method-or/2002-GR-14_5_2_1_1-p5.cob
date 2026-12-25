      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_1-p5
      *> rules: [2002-GR-14.5.2.1.1-p5, 2014-GR-14.9.27.3-10,
      *>    2014-GR-14.6.3-p7, 2014-GR-14.6.2.1.1-p5, GR-14.9.28.4-1,
      *>    GR-14.6.2.2-p5, 2002-GR-14.8.27.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.5.2.1.1 p5 (State of a function, method, or program).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       M-MAIN.
           CALL "SUBP"
           CALL "SUBP"
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       S-MAIN.
           ADD 1 TO CNT
           IF CNT = 1
               PERFORM P1
               DISPLAY "AFTER PERFORM"
               GOBACK
           END-IF.
       P1.
           IF CNT = 1
               DISPLAY "P1 FIRST"
               GOBACK
           END-IF
           DISPLAY "P1 SECOND".
       P2.
           DISPLAY "P2"
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
