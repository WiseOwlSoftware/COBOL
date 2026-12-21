      *>--- conformance-case
      *> id: SR-8_8_2-3
      *> rules: [SR-8.8.2-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR3 (Expressions). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARENS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99 VALUE 0.
       01 Y PIC 99 VALUE 0.
       01  X-E PIC Z9.
       01  Y-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE X = ((2 + 3) * (4 - 1)) / 5
           MOVE X TO X-E
           DISPLAY X-E
           COMPUTE Y = (10 - (2 * (3 + 1))) * 3
           MOVE Y TO Y-E
           DISPLAY Y-E
           IF (X = 3) AND ((Y > 1) OR (X < 0))
               DISPLAY "OK"
           ELSE
               DISPLAY "NG"
           END-IF
           STOP RUN.
