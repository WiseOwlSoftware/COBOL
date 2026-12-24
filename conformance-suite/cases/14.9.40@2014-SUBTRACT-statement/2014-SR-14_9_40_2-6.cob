      *>--- conformance-case
      *> id: 2014-SR-14_9_40_2-6
      *> rules: [2014-SR-14.9.40.2-6]
      *> accept: [2014]
      *> requires: [2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.40.2 SR6 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF STRONG.
          05 P PIC 9(3).
       01 S1 TYPE T1.
       01 S2 TYPE T1.
       01 V1.
          05 P PIC 9(3) VALUE 2.
          05 D PIC X DYNAMIC LENGTH LIMIT 5.
       01 V2.
          05 P PIC 9(3) VALUE 9.
          05 D PIC X DYNAMIC LENGTH LIMIT 5.
       01 P-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 4 TO P OF S1
           MOVE 10 TO P OF S2
           SUBTRACT CORRESPONDING S1 FROM S2
           MOVE P OF S2 TO P-E
           DISPLAY "STRONG " P-E
           SUBTRACT CORRESPONDING V1 FROM V2
           MOVE P OF V2 TO P-E
           DISPLAY "VARLEN " P-E
           STOP RUN.
