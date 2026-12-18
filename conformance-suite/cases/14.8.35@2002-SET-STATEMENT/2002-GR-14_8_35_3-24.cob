      *>--- conformance-case
      *> id: 2002-GR-14_8_35_3-24
      *> rules: [2002-GR-14.8.35.3-24]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.3 GR24 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-PTR USAGE POINTER VALUE NULL.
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
