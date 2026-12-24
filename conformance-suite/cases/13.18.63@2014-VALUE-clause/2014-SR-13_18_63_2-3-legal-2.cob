      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-3-legal-2
      *> rules: [2014-SR-13.18.63.2-3]
      *> accept: [2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.63.2 SR3 (VALUE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALOK2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(3).
          88 LOW-N VALUE 1 WHEN SET TO FALSE IS -5.
       01 M PIC S9(3).
          88 VALUE -5 IS INVALID.
       01 N-E PIC -ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOW-N TO FALSE
           MOVE N TO N-E
           DISPLAY "N=" N-E
           MOVE 0 TO M
           VALIDATE M
           DISPLAY "OK"
           STOP RUN.
