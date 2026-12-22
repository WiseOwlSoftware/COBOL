      *>--- conformance-case
      *> id: 2014-GR-14_9_19_3-7
      *> rules: [2014-GR-14.9.19.3-7]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.19.3 GR7 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR7SEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 X1 PIC X(2) VALUE "ab".
          05 N1 PIC 9 VALUE 3.
          05 X2 PIC X(2) VALUE "cd".
       01 BAD-X PIC X VALUE "A".
       01 BAD-N REDEFINES BAD-X PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       H-P.
           DISPLAY "AT-N1 [" X1 "][" X2 "]".
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INITIALIZE G REPLACING ALPHANUMERIC DATA BY "zz"
               NUMERIC DATA BY BAD-N.
           DISPLAY "NOT REACHED".
           STOP RUN.
