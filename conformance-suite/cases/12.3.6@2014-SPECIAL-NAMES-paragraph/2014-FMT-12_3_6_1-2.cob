      *>--- conformance-case
      *> id: 2014-FMT-12_3_6_1-2
      *> rules: [2014-FMT-12.3.6.1]
      *> accept: [2014]
      *> requires: [2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.6.1 (SPECIAL-NAMES paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF024.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE DS-P IS PREFIXED
           DYNAMIC LENGTH STRUCTURE DS-PD PREFIXED DELIMITED
           DYNAMIC LENGTH DS-D IS DELIMITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC X DYNAMIC LENGTH DS-P LIMIT IS 20.
       01 D2 PIC X DYNAMIC LENGTH DS-PD LIMIT IS 20.
       01 D3 PIC X DYNAMIC LENGTH DS-D LIMIT IS 20.
       01 N1 PIC 99.
       01 N3 PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "abc" TO D1
           MOVE D1 TO D2
           MOVE "abcde" TO D3
           MOVE FUNCTION LENGTH(D1) TO N1
           MOVE FUNCTION LENGTH(D3) TO N3
           DISPLAY D1 "|" N1(1:2) "|" D2 "|" D3 "|" N3(1:2)
           STOP RUN.
