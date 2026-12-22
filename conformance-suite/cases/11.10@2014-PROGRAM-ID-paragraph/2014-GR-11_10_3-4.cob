      *>--- conformance-case
      *> id: 2014-GR-11_10_3-4
      *> rules: [2014-GR-11.10.3-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.10.3 GR4 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19RTOP IS RECURSIVE.
       PROCEDURE DIVISION.
           CALL "S19RMID"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19RMID.
       PROCEDURE DIVISION.
           CALL "S19RLEA"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19RLEA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO N
           IF N = 1
               DISPLAY "LEAF FIRST"
               CALL "S19RLEA"
                   ON EXCEPTION DISPLAY "LEAF NOT RECURSIVE"
               END-CALL
           ELSE
               DISPLAY "LEAF AGAIN"
           END-IF
           GOBACK.
       END PROGRAM S19RLEA.
       END PROGRAM S19RMID.
       END PROGRAM S19RTOP.
