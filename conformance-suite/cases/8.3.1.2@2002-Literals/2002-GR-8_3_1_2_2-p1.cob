      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_2-p1
      *> rules: [2002-GR-8.3.1.2.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.2 p1 (Literals). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99 VALUE 12.
       01 Y PIC 999 VALUE 0.
       01  X-E PIC Z9.
       01  Y-E PIC ZZ9.
       PROCEDURE DIVISION.
           ADD 3 TO X.
           COMPUTE Y = X * 10 + 7.
           IF Y > 99
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC"
           END-IF.
           MOVE X TO X-E
           DISPLAY X-E.
           MOVE Y TO Y-E
           DISPLAY Y-E.
           STOP RUN.
