      *>--- conformance-case
      *> id: 2014-GR-14_9_27_3-7
      *> rules: [2014-GR-14.9.27.3-7]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.27.3 GR7 (PERFORM statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR7Z.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO N
           PERFORM N TIMES
               DISPLAY "BODY"
           END-PERFORM
           DISPLAY "END"
           STOP RUN.
