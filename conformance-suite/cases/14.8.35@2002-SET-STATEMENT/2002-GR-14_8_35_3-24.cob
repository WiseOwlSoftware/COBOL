      *>--- conformance-case
      *> id: 2002-GR-14_8_35_3-24
      *> rules: [2002-GR-14.8.35.3-24, 2014-GR-14.9.35.3-27]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.3 GR24 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 13.16.61.1 VALUE formats take literal-n; NULL is not a literal.
      *> Data-pointer starts null with no VALUE (13.16.61.3). GR24: a
      *> reference to saved locale is put in identifier-11; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-PTR USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-PTR = NULL
               DISPLAY "BEFORE NULL"
           ELSE
               DISPLAY "BEFORE NOT NULL"
           END-IF
           SET WS-PTR TO LOCALE USER-DEFAULT
           IF WS-PTR = NULL
               DISPLAY "AFTER NULL"
           ELSE
               DISPLAY "AFTER NOT NULL"
           END-IF
           STOP RUN.
