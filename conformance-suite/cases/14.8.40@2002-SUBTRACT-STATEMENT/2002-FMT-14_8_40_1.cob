      *>--- conformance-case
      *> id: 2002-FMT-14_8_40_1
      *> rules: [2002-FMT-14.8.40.1, FMT-14.9.44.2, GR-14.7.5-p6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.40.1 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 3.
       01 B PIC 9 VALUE 2.
       01 C PIC 99 VALUE 10.
       01 D PIC 99 VALUE 20.
       01 E PIC 99 VALUE 0.
       01 F PIC 9.9.
       01 G PIC S9 VALUE -5.
       01 GE PIC -9.
       01 X.
          05 P PIC 99 VALUE 1.
          05 Q PIC 99 VALUE 2.
       01 Y.
          05 P PIC 99 VALUE 10.
          05 Q PIC 99 VALUE 20.
          05 R PIC 99 VALUE 30.
       01  C-E PIC Z9.
       01  D-E PIC Z9.
       01  E-E PIC Z9.
       01  P-E1 PIC Z9.
       01  Q-E1 PIC Z9.
       01  R-E1 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT A B FROM C D
               ON SIZE ERROR DISPLAY "ERR1"
               NOT ON SIZE ERROR DISPLAY "OK1"
           END-SUBTRACT
           MOVE C TO C-E
           DISPLAY C-E
           MOVE D TO D-E
           DISPLAY D-E
           SUBTRACT 4 FROM 10 GIVING E
           MOVE E TO E-E
           DISPLAY E-E
           SUBTRACT 1.25 FROM 5 GIVING F ROUNDED
           DISPLAY F
           SUBTRACT 7 FROM G
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-SUBTRACT
           MOVE G TO GE
           DISPLAY GE
           SUBTRACT 7 FROM G
               ON SIZE ERROR DISPLAY "ONLY ON SIZE ERROR"
           END-SUBTRACT
           SUBTRACT 1 FROM C
               NOT ON SIZE ERROR DISPLAY "ONLY NOT ON SIZE ERROR"
           END-SUBTRACT
           MOVE C TO C-E
           DISPLAY C-E
           SUBTRACT CORRESPONDING X FROM Y
           MOVE P OF Y TO P-E1
           DISPLAY P-E1
           MOVE Q OF Y TO Q-E1
           DISPLAY Q-E1
           MOVE R OF Y TO R-E1
           DISPLAY R-E1
           STOP RUN.
