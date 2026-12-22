      *>--- conformance-case
      *> id: SR-12_3_7_3-14
      *> rules: [SR-12.3.7.3-14, 2014-FMT-12.3.6.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.7.3 SR14 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHLIT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS MY-ALPHA.
       SPECIAL-NAMES.
           ALPHABET MY-ALPHA IS "Z" "Y" "A" THROUGH "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-Z PIC X VALUE "Z".
       01  W-Y PIC X VALUE "Y".
       01  W-A PIC X VALUE "A".
       01  W-B PIC X VALUE "B".
       01  W-C PIC X VALUE "C".
       01  W-D PIC X VALUE "D".
       PROCEDURE DIVISION.
           IF W-Z < W-A
               DISPLAY "Z BEFORE A"
           ELSE
               DISPLAY "Z NOT BEFORE A"
           END-IF
           IF W-Z < W-Y
               DISPLAY "Z BEFORE Y"
           ELSE
               DISPLAY "Z NOT BEFORE Y"
           END-IF
           IF W-Y < W-B
               DISPLAY "Y BEFORE B"
           ELSE
               DISPLAY "Y NOT BEFORE B"
           END-IF
           IF W-C < W-D
               DISPLAY "C BEFORE D"
           ELSE
               DISPLAY "C NOT BEFORE D"
           END-IF
           IF W-Y < W-D
               DISPLAY "Y BEFORE D"
           ELSE
               DISPLAY "Y NOT BEFORE D"
           END-IF
           STOP RUN.
