      *>--- conformance-case
      *> id: 2014-SR-14_9_40_2-6
      *> rules: [2014-SR-14.9.40.2-6, SR-14.9.44.3-6]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:14.9.40.2 SR6 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The groups are national (7 - 2 = 5), strongly typed (10 - 4 =
      *> 6) and variable-length (9 - 2 = 7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 GROUP-USAGE NATIONAL.
          05 Q PIC 9(3) VALUE 2.
       01 N2 GROUP-USAGE NATIONAL.
          05 Q PIC 9(3) VALUE 7.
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
           SUBTRACT CORRESPONDING N1 FROM N2
           MOVE Q OF N2 TO P-E
           DISPLAY "NATIONAL " P-E
           MOVE 4 TO P OF S1
           MOVE 10 TO P OF S2
           SUBTRACT CORRESPONDING S1 FROM S2
           MOVE P OF S2 TO P-E
           DISPLAY "STRONG " P-E
           SUBTRACT CORRESPONDING V1 FROM V2
           MOVE P OF V2 TO P-E
           DISPLAY "VARLEN " P-E
           STOP RUN.
