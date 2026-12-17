      *>--- conformance-case
      *> id: 2002-GR-14_8_4_3-3
      *> rules: [2002-GR-14.8.4.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.3 GR3 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "SUBPROG"
               ON EXCEPTION
                   DISPLAY "EXCEPTION"
               NOT ON EXCEPTION
                   DISPLAY "NOT EXCEPTION"
           END-CALL
           DISPLAY "END"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       PROCEDURE DIVISION.
           DISPLAY "IN SUB"
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
