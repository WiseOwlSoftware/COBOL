      *>--- conformance-case
      *> id: 2002-SR-8_8_2-3
      *> rules: [2002-SR-8.8.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.2 SR3 (Expressions). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARENS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(3).
       01 Y PIC 9(3).
       01  X-E PIC ZZ9.
       01  Y-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE X = (2 + 3) * 4
           MOVE X TO X-E
           DISPLAY X-E
           COMPUTE Y = ((1 + 2) * (3 + 4)) - (10 - (2 + 3))
           MOVE Y TO Y-E
           DISPLAY Y-E
           IF NOT (X = 20 AND Y = 0)
               DISPLAY "COND OK"
           ELSE
               DISPLAY "COND BAD"
           END-IF
           STOP RUN.
