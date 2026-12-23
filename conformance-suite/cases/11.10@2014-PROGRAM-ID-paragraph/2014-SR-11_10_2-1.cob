      *>--- conformance-case
      *> id: 2014-SR-11_10_2-1
      *> rules: [2014-SR-11.10.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.10.2 SR1 (PROGRAM-ID paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19NMAIN.
       PROCEDURE DIVISION.
           CALL "S19NEXT"
               ON EXCEPTION DISPLAY "MISSED"
           END-CALL
           STOP RUN.
       END PROGRAM S19NMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19NSUB AS N"S19NEXT".
       PROCEDURE DIVISION.
           DISPLAY "REACHED BY NATIONAL LITERAL"
           GOBACK.
       END PROGRAM S19NSUB.
