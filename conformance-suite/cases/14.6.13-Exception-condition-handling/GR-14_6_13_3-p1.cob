      *>--- conformance-case
      *> id: GR-14_6_13_3-p1
      *> rules: [GR-14.6.13.3-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.3 (Exception condition handling). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2023 new-09 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EX1 PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM 2 TIMES
           CALL "RELSS"
               ON EXCEPTION
                   DISPLAY "EXC " FUNCTION TRIM(
                       FUNCTION EXCEPTION-STATUS)
               NOT ON EXCEPTION DISPLAY "NOT-EXC"
           END-CALL
           END-PERFORM.
           CANCEL "RELSS".
           DISPLAY "CANCELED".
           STOP RUN.
       END PROGRAM RELS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELSS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EX1 PIC X(8) EXTERNAL.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SUB-RAN"
           GOBACK.
       END PROGRAM RELSS.
